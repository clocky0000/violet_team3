package com.violet.backend.seller;

import com.violet.backend.auth.SellerPrincipal;
import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.config.SolapiProperties;
import com.violet.backend.notification.SolapiSmsGateway;
import com.violet.backend.seller.domain.PhoneChangeOtp;
import com.violet.backend.seller.domain.Seller;
import com.violet.backend.seller.repository.PhoneChangeOtpRepository;
import com.violet.backend.seller.repository.SellerRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.HexFormat;

@Service
public class SellerAccountService {
    private static final Logger log = LoggerFactory.getLogger(SellerAccountService.class);
    private static final SecureRandom RANDOM = new SecureRandom();
    private final SellerRepository sellers;
    private final PhoneChangeOtpRepository otps;
    private final PasswordEncoder passwordEncoder;
    private final SolapiSmsGateway smsGateway;
    private final SolapiProperties solapi;

    public SellerAccountService(SellerRepository sellers, PhoneChangeOtpRepository otps,
                                PasswordEncoder passwordEncoder, SolapiSmsGateway smsGateway,
                                SolapiProperties solapi) {
        this.sellers = sellers; this.otps = otps; this.passwordEncoder = passwordEncoder;
        this.smsGateway = smsGateway; this.solapi = solapi;
    }

    @Transactional(readOnly = true)
    public AccountDtos.AccountView account(Long sellerId) { return view(findSeller(sellerId)); }

    @Transactional
    public AccountDtos.PhoneChangeResponse requestPhoneChange(Long sellerId, AccountDtos.PhoneChangeRequest request) {
        Seller seller = findSeller(sellerId);
        String phone = normalizePhone(request.newPhone());
        if (phone.equals(seller.getPhoneNumber())) throw new BadRequestException("현재 전화번호와 같은 번호입니다.");
        if (sellers.existsByPhoneNumber(phone)) throw new BadRequestException("이미 가입된 전화번호입니다.");
        String code = "%06d".formatted(RANDOM.nextInt(1_000_000));
        LocalDateTime expiresAt = LocalDateTime.now().plusMinutes(5);
        otps.save(PhoneChangeOtp.create(sellerId, phone, hash(code), expiresAt));
        String text = "[바이올렛] 전화번호 변경 인증번호는 " + code + "입니다. (5분 이내 입력)";
        if (solapi.enabled() && !"logging".equalsIgnoreCase(solapi.provider())) smsGateway.send(phone, text);
        else log.info("[LOCAL ONLY] sellerId={} phone-change OTP={}", sellerId, code);
        return new AccountDtos.PhoneChangeResponse("인증번호를 전송했습니다.", expiresAt);
    }

    @Transactional
    public AccountDtos.AccountView verifyPhoneChange(Long sellerId, AccountDtos.PhoneVerifyRequest request) {
        Seller seller = findSeller(sellerId);
        String phone = normalizePhone(request.newPhone());
        if (sellers.existsByPhoneNumber(phone) && !phone.equals(seller.getPhoneNumber())) throw new BadRequestException("이미 가입된 전화번호입니다.");
        PhoneChangeOtp otp = otps.findTopBySellerIdAndTargetPhoneAndUsedFalseOrderByCreatedAtDesc(sellerId, phone)
                .orElseThrow(() -> new BadRequestException("먼저 전화번호 변경 인증번호를 요청해주세요."));
        if (otp.getExpiresAt().isBefore(LocalDateTime.now())) throw new BadRequestException("인증번호가 만료되었습니다.");
        if (otp.getAttempts() >= 5) throw new BadRequestException("인증번호 입력 횟수를 초과했습니다.");
        if (!hash(request.code()).equals(otp.getCodeHash())) { otp.increaseAttempts(); throw new BadRequestException("인증번호가 올바르지 않습니다."); }
        otp.markUsed(); seller.updatePhoneNumber(phone); sellers.save(seller);
        return view(seller);
    }

    @Transactional
    public void changePassword(Long sellerId, AccountDtos.PasswordChangeRequest request) {
        Seller seller = findSeller(sellerId);
        if (!passwordEncoder.matches(request.currentPassword(), seller.getPasswordHash())) throw new BadRequestException("현재 비밀번호가 올바르지 않습니다.");
        if (passwordEncoder.matches(request.newPassword(), seller.getPasswordHash())) throw new BadRequestException("현재 비밀번호와 다른 비밀번호를 입력해주세요.");
        seller.updatePasswordHash(passwordEncoder.encode(request.newPassword()));
    }

    private Seller findSeller(Long id) { return sellers.findById(id).orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다.")); }
    private AccountDtos.AccountView view(Seller s) { return new AccountDtos.AccountView(s.getSellerId(), s.getPhoneNumber(), s.getDisplayName(), s.getCreatedAt()); }
    private String normalizePhone(String input) {
        String digits = input == null ? "" : input.replaceAll("[^0-9]", "");
        if (!digits.matches("01[0-9]{8,9}")) throw new BadRequestException("전화번호 형식이 올바르지 않습니다.");
        return digits;
    }
    private String hash(String value) {
        try { return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8))); }
        catch (Exception e) { throw new IllegalStateException("인증번호를 처리할 수 없습니다.", e); }
    }
}
