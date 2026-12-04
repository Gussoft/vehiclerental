package pe.rentcar.model;

import pe.rentcar.domain.VehicleStatus;
import jakarta.persistence.*;

import java.math.BigDecimal;

import lombok.*;

@Entity
@Table(name = "vehicles")
@Getter
@Setter
@NoArgsConstructor
public class Vehicle {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false, unique = true)
    private String plate;
    @Column(nullable = false)
    private String brand;
    @Column(nullable = false)
    private String model;
    private Integer year;
    private String category;
    private Integer seats;
    @Column(name = "hourly_rate", nullable = false, precision = 10, scale = 2)
    private BigDecimal hourlyRate;
    @Column(name = "daily_rate", nullable = false, precision = 10, scale = 2)
    private BigDecimal dailyRate;
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private VehicleStatus status;
    @ManyToOne(optional = false)
    private Agency currentAgency;
    private String description;
}
