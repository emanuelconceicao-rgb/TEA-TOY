package KEVINSTECH.teatoy;


public class Relatorio {
	private String idBrinquedo;
    private int botao_pressionado;
    private String tema_ativo;
    private String tela;
    private String horario;

    // Getters e Setters
    public String getIdBrinquedo() {return idBrinquedo;}
    public void setIdBrinquedo(String idBrinquedo) {
		this.idBrinquedo = idBrinquedo;
	}
    
	public String getTela() {
		return tela;
	}
	public void setTela(String tela) {
		this.tela = tela;
	}
	public int getBotao_pressionado() { return botao_pressionado; }
    public void setBotao_pressionado(int b) { this.botao_pressionado = b; }
    
    public String getTema_ativo() { return tema_ativo; }
    public void setTema_ativo(String t) { this.tema_ativo = t; }
    
    public String getHorario() { return horario; }
    public void setHorario(String h) { this.horario = h; }
}