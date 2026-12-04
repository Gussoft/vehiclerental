package pe.rentcar.model;

import pe.rentcar.domain.RentalStatus;
import jakarta.persistence.*;

import java.time.LocalDateTime;
import java.math.BigDecimal;

import lombok.*;

@Entity
@Table(name = "rentals")
@Getter
@Setter
@NoArgsConstructor
public class Rental {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(optional = false)
    private AppUser user;
    @ManyToOne(optional = false)
    private Vehicle vehicle;
    @ManyToOne(optional = false)
    @JoinColumn(name = "pickup_agency_id")
    private Agency pickupAgency;
    @ManyToOne(optional = false)
    @JoinColumn(name = "return_agency_id")
    private Agency returnAgency;
    @Column(nullable = false)
    private LocalDateTime startAt;
    @Column(nullable = false)
    private LocalDateTime endAt;
    @Column(nullable = false, precision = 10, scale = 2)
    private BigDecimal total;
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private RentalStatus status;
    @Column(nullable = false)
    private LocalDateTime createdAt;
    private LocalDateTime returnedAt;
}
