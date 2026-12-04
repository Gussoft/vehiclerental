package pe.rentcar.service;

import com.lowagie.text.*;
import com.lowagie.text.pdf.PdfWriter;
import org.springframework.stereotype.Service;
import pe.rentcar.model.*;
import pe.rentcar.exception.BusinessException;
import org.springframework.http.HttpStatus;

import java.io.*;

@Service
public class VoucherService {
    public byte[] generate(Rental r, Payment p) {
        try {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            Document d = new Document();
            PdfWriter.getInstance(d, out);
            d.open();
            d.add(new Paragraph("RENTCAR PERÚ - COMPROBANTE DE RESERVA", FontFactory.getFont(FontFactory.HELVETICA_BOLD, 16)));
            d.add(new Paragraph("Voucher referencial #" + r.getId()));
            d.add(new Paragraph("Cliente: " + r.getUser().getFirstName() + " " + r.getUser().getLastName()));
            d.add(new Paragraph("Documento: " + r.getUser().getDocumentType() + " " + r.getUser().getDocumentNumber()));
            d.add(new Paragraph("Vehículo: " + r.getVehicle().getBrand() + " " + r.getVehicle().getModel() + " / " + r.getVehicle().getPlate()));
            d.add(new Paragraph("Recojo: " + r.getPickupAgency().getName() + " - " + r.getPickupAgency().getDepartment()));
            d.add(new Paragraph("Devolución: " + r.getReturnAgency().getName() + " - " + r.getReturnAgency().getDepartment()));
            d.add(new Paragraph("Desde: " + r.getStartAt() + " | Hasta: " + r.getEndAt()));
            d.add(new Paragraph("Importe: S/ " + r.getTotal() + " | Método: " + p.getMethod() + " | Estado: " + p.getStatus()));
            d.add(new Paragraph("Este documento no reemplaza el comprobante tributario electrónico."));
            d.close();
            return out.toByteArray();
        } catch (Exception e) {
            throw new BusinessException("No se pudo generar el voucher", HttpStatus.INTERNAL_SERVER_ERROR);
        }
    }
}
