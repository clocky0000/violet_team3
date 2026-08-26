package com.violet.backend.auth;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.config.SolapiProperties;
import com.violet.backend.notification.SolapiSmsGateway;
import com.violet.backend.seller.domain.Seller;
import com.violet.backend.seller.repository.SellerRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.HexFormat;
import java.util.Locale;

@Service
public class SellerAuthService {
    private final SellerRepository sellerRepository;
    private final PasswordEncoder passwordEncoder;
    private final TokenService tokenService;
    private final SellerSignupOtpRepository signupOtps;
    private final SolapiSmsGateway smsGateway;
    private final SolapiProperties solapi;
    private static final SecureRandom RANDOM = new SecureRandom();

    public SellerAuthService(SellerRepository sellerRepository, PasswordEncoder passwordEncoder, TokenService tokenService,
                             SellerSignupOtpRepository signupOtps, SolapiSmsGateway smsGateway, SolapiProperties solapi) {
        this.sellerRepository = sellerRepository; this.passwordEncoder = passwordEncoder; this.tokenService = tokenService;
        this.signupOtps = signupOtps; this.smsGateway = smsGateway; this.solapi = solapi;
    }

    @Transactional
    public AuthDtos.AuthResponse signup(AuthDtos.SignupRequest request) {
        String phone = normalizePhone(request.phoneNumber());
        if (sellerRepository.existsByPhoneNumber(phone)) throw new BadRequestException("이미 가입된 전화번호입니다.");
        if (!request.agreedTerms() || !request.agreedPrivacy()) throw new BadRequestException("필수 약관에 동의해야 합니다.");
        SellerSignupOtp otp = signupOtps.findTopByTargetPhoneAndUsedFalseOrderByCreatedAtDesc(phone).orElseThrow(() -> new BadRequestException("먼저 휴대폰 인증번호를 요청해주세요."));
        if (otp.getExpiresAt().isBefore(LocalDateTime.now())) throw new BadRequestException("인증번호가 만료되었습니다.");
        if (otp.getAttempts() >= 5) throw new BadRequestException("인증번호 입력 횟수를 초과했습니다.");
        if (!hash(request.otpCode()).equals(otp.getCodeHash())) { otp.increaseAttempts(); throw new BadRequestException("인증번호가 올바르지 않습니다."); }
        otp.markUsed();
        Seller seller = Seller.create(phone, passwordEncoder.encode(request.password()), request.displayName());
        seller = sellerRepository.save(seller);
        return response(seller);
    }

    @Transactional(readOnly = true)
    public AuthDtos.AuthResponse login(AuthDtos.LoginRequest request) {
        Seller seller = sellerRepository.findByPhoneNumber(normalizePhone(request.phoneNumber()))
                .orElseThrow(() -> new BadRequestException("전화번호 또는 비밀번호가 올바르지 않습니다."));
        if (!passwordEncoder.matches(request.password(), seller.getPasswordHash())) throw new BadRequestException("전화번호 또는 비밀번호가 올바르지 않습니다.");
        return response(seller);
    }

    @Transactional(readOnly = true)
    public Seller get(Long id) { return sellerRepository.findById(id).orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다: " + id)); }

    @Transactional
    public AuthDtos.SignupOtpResponse requestSignupOtp(AuthDtos.SignupOtpRequest request) {
        String phone = normalizePhone(request.phoneNumber());
        if (!phone.matches("01[0-9]{8,9}")) throw new BadRequestException("전화번호 형식이 올바르지 않습니다.");
        if (sellerRepository.existsByPhoneNumber(phone)) throw new BadRequestException("이미 가입된 전화번호입니다.");
        String code = "%06d".formatted(RANDOM.nextInt(1_000_000));
        LocalDateTime expiresAt = LocalDateTime.now().plusMinutes(5);
        signupOtps.save(SellerSignupOtp.create(phone, hash(code), expiresAt));
        String text = "[바이올렛] 셀러 가입 인증번호는 " + code + "입니다. (5분 이내 입력)";
        if (solapi.enabled() && !"logging".equalsIgnoreCase(solapi.provider())) smsGateway.send(phone, text);
        else org.slf4j.LoggerFactory.getLogger(SellerAuthService.class).info("[LOCAL ONLY] signup phone={} OTP={}", phone, code);
        return new AuthDtos.SignupOtpResponse("인증번호를 전송했습니다.", expiresAt);
    }

    public String normalizePhone(String value) { return value == null ? "" : value.replaceAll("[^0-9+]", "").toLowerCase(Locale.ROOT); }
    private AuthDtos.AuthResponse response(Seller s) { return new AuthDtos.AuthResponse(s.getSellerId(), s.getPhoneNumber(), s.getDisplayName(), s.getPublicSlug(), tokenService.issue(s.getSellerId(), s.getDisplayName())); }
    private String hash(String value) { try { return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8))); } catch (Exception e) { throw new IllegalStateException("인증번호를 처리할 수 없습니다.", e); } }
}
