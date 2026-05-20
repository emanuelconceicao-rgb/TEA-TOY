package KEVINSTECH.teatoy;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*") 
public class TeaToyController {

    private String temaAtual = "cores"; 
    private List<Relatorio> historico = new ArrayList<>();

    // 1. ESP32 consulta o tema
    @GetMapping("/config")
    public Map<String, String> getConfig() {
        return Collections.singletonMap("tema_atual", temaAtual);
    }

    // 2. Flutter muda o tema
    @PostMapping("/config")
    public Map<String, String> setConfig(@RequestBody Map<String, String> payload) {
        if (payload.containsKey("novo_tema")) {
            this.temaAtual = payload.get("novo_tema");
            System.out.println("Professor mudou tema para: " + temaAtual);
        }
        return Collections.singletonMap("tema_atual", temaAtual);
    }

    // 3. ESP32 envia o clique com ID do Brinquedo (QR Code)
    @PostMapping("/report")
    public String receberRelatorio(@RequestBody Relatorio novoRelatorio) {
        novoRelatorio.setHorario(LocalDateTime.now().toString());
        
        // Agora o relatório traz o idBrinquedo do QR Code
        historico.add(novoRelatorio);
        
        System.out.println("\n[NOVA INTERAÇÃO]");
        System.out.println("ID do Brinquedo (QR Code): " + novoRelatorio.getIdBrinquedo());
        System.out.println("Botão Pressionado: " + novoRelatorio.getBotao_pressionado());
        System.out.println("Tema no momento: " + novoRelatorio.getTema_ativo());
        System.out.println("Mostrando na TELA: "+novoRelatorio.getTela());
        return "OK";
    }

    // 4. Flutter busca o histórico total
    @GetMapping("/reports")
    public List<Relatorio> getReports() {
        return historico;
    }
}