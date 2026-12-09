package entidades;

public class ReporteRankingPlato {
	private String nombrePlato;
	private int unidadesVendidas;
	private double ingresoTotal;

	public ReporteRankingPlato() {
	}

	public String getNombrePlato() {
		return nombrePlato;
	}

	public void setNombrePlato(String nombrePlato) {
		this.nombrePlato = nombrePlato;
	}

	public int getUnidadesVendidas() {
		return unidadesVendidas;
	}

	public void setUnidadesVendidas(int unidadesVendidas) {
		this.unidadesVendidas = unidadesVendidas;
	}

	public double getIngresoTotal() {
		return ingresoTotal;
	}

	public void setIngresoTotal(double ingresoTotal) {
		this.ingresoTotal = ingresoTotal;
	}
}