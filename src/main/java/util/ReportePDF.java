
package util;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.Charset;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import java.text.DecimalFormat;

public class ReportePDF {

    private static final Charset ENCODING =
            Charset.forName("windows-1252");

    private static final DecimalFormat MONEDA =
            new DecimalFormat("#,##0.00");

    private static final int ANCHO = 595;
    private static final int ALTO = 842;

    /**
     * Genera el PDF de reportes de ventas.
     */
    public static byte[] generar(
            LocalDate fechaDesde,
            LocalDate fechaHasta,
            Object ventas,
            Map<String, Object> resumen,
            List<Map<String, Object>> ranking,
            List<Map<String, Object>> detalle) throws IOException {

        List<String> lineas = new ArrayList<>();

        DateTimeFormatter formato =
                DateTimeFormatter.ofPattern("dd/MM/yyyy");

        
        lineas.add("LA MESA - RESTAURANTE");
        lineas.add("REPORTE DE VENTAS");
        lineas.add("-----------------------------------------------");

        lineas.add("Periodo: "
                + fechaDesde.format(formato)
                + " al "
                + fechaHasta.format(formato));

        lineas.add("Generado: "
                + LocalDate.now().format(formato));

        lineas.add("");

        lineas.add("1. RESUMEN DE VENTAS");
        lineas.add("-----------------------------------------------");

        lineas.add("Ventas del periodo: S/. "
                + MONEDA.format(numero(ventas)));

        lineas.add("Pedidos atendidos: "
                + valor(resumen, "pedidosAtendidos"));

        lineas.add("Mesas atendidas: "
                + valor(resumen, "mesasAtendidas"));

        lineas.add("Pedidos para llevar: "
                + valor(resumen, "pedidosParaLlevar"));

        lineas.add("");

        lineas.add("2. RANKING DE PLATOS MAS VENDIDOS");
        lineas.add("-----------------------------------------------");

        lineas.add("PLATO | UNIDADES | IMPORTE");
        lineas.add("-----------------------------------------------");

        if (ranking != null && !ranking.isEmpty()) {

            int posicion = 1;

            for (Map<String, Object> plato : ranking) {

                String nombre = texto(plato.get("dish_name"));
                String unidades = texto(plato.get("units_sold"));
                String importe = MONEDA.format(
                        numero(plato.get("total_revenue"))
                );

                lineas.add(posicion + ". "
                        + nombre
                        + " | " + unidades
                        + " | S/. " + importe);

                posicion++;
            }

        } else {
            lineas.add("No existen platos vendidos.");
        }

        lineas.add("");

        lineas.add("3. DETALLE DE COMPROBANTES");
        lineas.add("-----------------------------------------------");

        if (detalle != null && !detalle.isEmpty()) {

            for (Map<String, Object> venta : detalle) {

                lineas.add("Comprobante: "
                        + texto(venta.get("receipt_number")));

                lineas.add("Fecha / Hora: "
                        + texto(venta.get("sale_time")));

                lineas.add("Mesa: "
                        + texto(venta.get("table_number")));

                lineas.add("Empleado: "
                        + texto(venta.get("employee_name")));

                lineas.add("Metodo de pago: "
                        + texto(venta.get("payment_method")));

                lineas.add("Total: S/. "
                        + MONEDA.format(
                                numero(venta.get("total_amount"))
                        ));

                lineas.add("Estado: "
                        + texto(venta.get("status")));

                lineas.add("-----------------------------------------------");
            }

        } else {

            lineas.add("No existen comprobantes registrados.");
        }

        lineas.add("");
        lineas.add("Fin del reporte - LA MESA");

        return crearPDF(lineas);
    }

   
    private static byte[] crearPDF(List<String> lineas)
            throws IOException {

        int lineasPorPagina = 48;

        List<byte[]> objetos = new ArrayList<>();

        int cantidadPaginas =
                Math.max(1, (int) Math.ceil(
                        lineas.size() / (double) lineasPorPagina
                ));

        int idCatalogo = 1;
        int idPaginas = 2;
        int idFuente = 3;

        int siguienteId = 4;

        List<Integer> idsContenido = new ArrayList<>();
        List<Integer> idsPagina = new ArrayList<>();

     
        objetos.add(bytes(
                "<< /Type /Font /Subtype /Type1 "
                + "/BaseFont /Helvetica "
                + "/Encoding /WinAnsiEncoding >>"
        ));

        
        for (int pagina = 0; pagina < cantidadPaginas; pagina++) {

            int inicio = pagina * lineasPorPagina;

            int fin = Math.min(
                    inicio + lineasPorPagina,
                    lineas.size()
            );

            StringBuilder contenido = new StringBuilder();

            contenido.append("BT\n");
            contenido.append("/F1 10 Tf\n");
            contenido.append("50 790 Td\n");
            contenido.append("14 TL\n");

            for (int i = inicio; i < fin; i++) {

                String texto = limitar(lineas.get(i), 85);

                contenido.append("(")
                         .append(escaparPDF(texto))
                         .append(") Tj\n");

                contenido.append("T*\n");
            }

            contenido.append("ET\n");

            byte[] datosContenido =
                    contenido.toString().getBytes(ENCODING);

            int idContenido = siguienteId++;

            idsContenido.add(idContenido);

            ByteArrayOutputStream stream =
                    new ByteArrayOutputStream();

            stream.write(bytes(
                    "<< /Length " + datosContenido.length
                    + " >>\nstream\n"
            ));

            stream.write(datosContenido);

            stream.write(bytes("\nendstream"));

            objetos.add(stream.toByteArray());

            int idPagina = siguienteId++;

            idsPagina.add(idPagina);

            objetos.add(bytes(
                    "<< /Type /Page "
                    + "/Parent " + idPaginas + " 0 R "
                    + "/MediaBox [0 0 " + ANCHO + " " + ALTO + "] "
                    + "/Resources << /Font << /F1 "
                    + idFuente + " 0 R >> >> "
                    + "/Contents " + idContenido + " 0 R >>"
            ));
        }

        StringBuilder paginas = new StringBuilder();

        paginas.append("<< /Type /Pages /Kids [");

        for (int id : idsPagina) {
            paginas.append(id).append(" 0 R ");
        }

        paginas.append("] /Count ")
               .append(cantidadPaginas)
               .append(" >>");

        ByteArrayOutputStream pdf = new ByteArrayOutputStream();

        pdf.write(bytes("%PDF-1.4\n"));

        List<Integer> posiciones = new ArrayList<>();
        posiciones.add(0);

        agregarObjeto(pdf, posiciones, idCatalogo,
                "<< /Type /Catalog /Pages "
                + idPaginas + " 0 R >>");

        agregarObjeto(pdf, posiciones, idPaginas,
                paginas.toString());

        agregarObjetoExistente(pdf, posiciones, idFuente,
                objetos.get(0));

        for (int i = 1; i < objetos.size(); i++) {

            agregarObjetoExistente(
                    pdf,
                    posiciones,
                    i + 3,
                    objetos.get(i)
            );
        }

        int posicionXref = pdf.size();

        pdf.write(bytes(
                "xref\n0 " + posiciones.size() + "\n"
        ));

        pdf.write(bytes("0000000000 65535 f \n"));

        for (int i = 1; i < posiciones.size(); i++) {

            pdf.write(bytes(String.format(
                    "%010d 00000 n \n",
                    posiciones.get(i)
            )));
        }

        pdf.write(bytes(
                "trailer\n<< /Size " + posiciones.size()
                + " /Root 1 0 R >>\n"
                + "startxref\n"
                + posicionXref
                + "\n%%EOF"
        ));

        return pdf.toByteArray();
    }

    private static void agregarObjeto(
            ByteArrayOutputStream pdf,
            List<Integer> posiciones,
            int id,
            String contenido) throws IOException {

        posiciones.add(pdf.size());

        pdf.write(bytes(id + " 0 obj\n"));
        pdf.write(bytes(contenido));
        pdf.write(bytes("\nendobj\n"));
    }

    private static void agregarObjetoExistente(
            ByteArrayOutputStream pdf,
            List<Integer> posiciones,
            int id,
            byte[] contenido) throws IOException {

        posiciones.add(pdf.size());

        pdf.write(bytes(id + " 0 obj\n"));
        pdf.write(contenido);
        pdf.write(bytes("\nendobj\n"));
    }

    private static String escaparPDF(String texto) {

        return texto
                .replace("\\", "\\\\")
                .replace("(", "\\(")
                .replace(")", "\\)");
    }

    private static byte[] bytes(String texto) {

        return texto.getBytes(ENCODING);
    }

    private static String limitar(String texto, int maximo) {

        if (texto == null) return "";

        texto = texto.replace("\n", " ")
                     .replace("\r", " ");

        if (texto.length() > maximo) {
            return texto.substring(0, maximo - 3) + "...";
        }

        return texto;
    }

    private static String texto(Object valor) {

        return valor == null ? "" : valor.toString();
    }

    private static String valor(
            Map<String, Object> mapa,
            String clave) {

        if (mapa == null) return "0";

        return texto(mapa.get(clave));
    }

    private static double numero(Object valor) {

        if (valor == null) return 0;

        try {
            return Double.parseDouble(valor.toString());
        } catch (Exception e) {
            return 0;
        }
    }
}
