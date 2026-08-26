package com.violet.backend.seller;

import com.violet.backend.auth.SellerPrincipal;
import jakarta.validation.Valid;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/seller/me/account")
public class SellerAccountController {
    private final SellerAccountService service;
    public SellerAccountController(SellerAccountService service) { this.service = service; }
    private Long id() { return ((SellerPrincipal) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).sellerId(); }

    @GetMapping public AccountDtos.AccountView account() { return service.account(id()); }
    @PostMapping("/phone-change/request") public AccountDtos.PhoneChangeResponse requestPhone(@Valid @RequestBody AccountDtos.PhoneChangeRequest r) { return service.requestPhoneChange(id(), r); }
    @PostMapping("/phone-change/verify") public AccountDtos.AccountView verifyPhone(@Valid @RequestBody AccountDtos.PhoneVerifyRequest r) { return service.verifyPhoneChange(id(), r); }
    @PutMapping("/password") public void password(@Valid @RequestBody AccountDtos.PasswordChangeRequest r) { service.changePassword(id(), r); }
}
