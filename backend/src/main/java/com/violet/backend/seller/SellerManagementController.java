package com.violet.backend.seller;

import com.violet.backend.auth.SellerPrincipal;
import com.violet.backend.seller.domain.*;
import jakarta.validation.Valid;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.http.MediaType;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/seller/me")
public class SellerManagementController {
    private final SellerManagementService service;

    public SellerManagementController(SellerManagementService service) { this.service = service; }
    private Long id() { return ((SellerPrincipal) SecurityContextHolder.getContext().getAuthentication().getPrincipal()).sellerId(); }

    @GetMapping public SellerManagementDtos.MeResponse me() { return service.me(id()); }
    @PutMapping("/profile") public SellerManagementDtos.MeResponse profile(@Valid @RequestBody SellerManagementDtos.ProfileRequest r) { service.profile(id(), r); return service.me(id()); }
    @PostMapping(value = "/profile/image", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ProfileImageDtos.UploadResponse uploadProfileImage(@RequestPart("file") MultipartFile file) {
        return service.uploadProfileImage(id(), file);
    }
    @PutMapping("/policy") public SellerManagementDtos.MeResponse policy(@Valid @RequestBody SellerManagementDtos.PolicyRequest r) { service.policy(id(), r); return service.me(id()); }

    @GetMapping("/channels") public List<Channel> channels() { return service.channels(id()); }
    @PostMapping("/channels") public Channel addChannel(@Valid @RequestBody SellerManagementDtos.ChannelRequest r) { return service.addChannel(id(), r); }
    @PutMapping("/channels/{channelId}") public Channel updateChannel(@PathVariable Long channelId, @Valid @RequestBody SellerManagementDtos.ChannelRequest r) { return service.updateChannel(id(), channelId, r); }
    @DeleteMapping("/channels/{channelId}") public void deleteChannel(@PathVariable Long channelId) { service.deleteChannel(id(), channelId); }

    @GetMapping("/notices") public List<Notice> notices() { return service.notices(id()); }
    @PostMapping("/notices") public Notice addNotice(@Valid @RequestBody SellerManagementDtos.NoticeRequest r) { return service.addNotice(id(), r); }
    @PutMapping("/notices/{noticeId}") public Notice updateNotice(@PathVariable Long noticeId, @Valid @RequestBody SellerManagementDtos.NoticeRequest r) { return service.updateNotice(id(), noticeId, r); }
    @DeleteMapping("/notices/{noticeId}") public void deleteNotice(@PathVariable Long noticeId) { service.deleteNotice(id(), noticeId); }

    @GetMapping("/products") public List<SellerManagementDtos.ProductView> products() { return service.products(id()); }
    @PostMapping("/products") public SellerManagementDtos.ProductView addProduct(@Valid @RequestBody SellerManagementDtos.ProductRequest r) { return service.saveProduct(id(), null, r); }
    @PutMapping("/products/{productId}") public SellerManagementDtos.ProductView updateProduct(@PathVariable Long productId, @Valid @RequestBody SellerManagementDtos.ProductRequest r) { return service.saveProduct(id(), productId, r); }
    @PatchMapping("/products/{productId}/activation") public SellerManagementDtos.ProductView activation(@PathVariable Long productId, @Valid @RequestBody SellerManagementDtos.ActivationRequest r) { return service.setProductActive(id(), productId, r.active()); }
    @DeleteMapping("/products/{productId}") public void deleteProduct(@PathVariable Long productId) { service.deleteProduct(id(), productId); }

    @GetMapping("/availability/weekly") public List<WeeklySchedule> schedules() { return service.schedules(id()); }
    @PutMapping("/availability/weekly") public List<WeeklySchedule> schedules(@Valid @RequestBody List<SellerManagementDtos.ScheduleRequest> r) { return service.replaceSchedules(id(), r); }
    @GetMapping("/availability/settings") public AvailabilityDtos.SettingsResponse availabilitySettings(@RequestParam LocalDate from, @RequestParam LocalDate to) { return service.availabilitySettings(id(), from, to); }
    @GetMapping("/availability/slot-interval") public AvailabilityDtos.SlotIntervalResponse slotInterval() { return service.slotInterval(id()); }
    @GetMapping("/availability/holidays") public List<Holiday> holidays(@RequestParam LocalDate from, @RequestParam LocalDate to) { return service.holidays(id(), from, to); }
    @PostMapping("/availability/holidays") public Holiday addHoliday(@Valid @RequestBody SellerManagementDtos.HolidayRequest r) { return service.addHoliday(id(), r); }
    @PatchMapping("/availability/holidays/{holidayId}/activation") public Holiday holidayActivation(@PathVariable Long holidayId, @Valid @RequestBody SellerManagementDtos.ActivationRequest r) { return service.setHolidayActive(id(), holidayId, r.active()); }
    @DeleteMapping("/availability/holidays/{holidayId}") public void deleteHoliday(@PathVariable Long holidayId) { service.deleteHoliday(id(), holidayId); }
    @GetMapping("/availability/regular-holidays") public List<RecurringHoliday> recurringHolidays() { return service.recurringHolidays(id()); }
    @PutMapping("/availability/regular-holidays") public RecurringHoliday recurringHoliday(@Valid @RequestBody SellerManagementDtos.RegularHolidayRequest r) { return service.saveRecurringHoliday(id(), r); }
    @PutMapping("/availability/regular-holidays/bulk") public List<RecurringHoliday> recurringHolidays(@Valid @RequestBody AvailabilityDtos.RegularHolidaysBulkRequest r) { return service.replaceRecurringHolidays(id(), r); }
    @DeleteMapping("/availability/regular-holidays/{dayOfWeek}") public void deleteRecurringHoliday(@PathVariable short dayOfWeek) { service.deleteRecurringHoliday(id(), dayOfWeek); }
}
