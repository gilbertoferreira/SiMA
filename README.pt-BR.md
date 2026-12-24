# SiMA (Simple Monitor Advanced)

Widget experimental para KDE Plasma 6, com uma identidade própria, inspirado no uso de sensores do Monitor do Sistema e no projeto Simple System Monitor.

Os dados são obtidos diretamente do serviço de sensores KSystemStats do Plasma, via org.kde.ksysguard.sensors. Não executa shell, cat, lm-sensors, scripts auxiliares ou serviços de coleta adicionais.

## Instalar

```bash
kpackagetool6 -t Plasma/Applet -i sima-0.1.2.plasmoid
```

Para atualizar uma instalação existente, use `-u` em vez de `-i`. Adicione o SiMA (Simple Monitor Advanced) pelo seletor de widgets do Plasma. O widget original não é alterado.

## Configuração

- Aparência: título, frequência dos núcleos, temperaturas por núcleo (quando disponíveis), histórico de utilização total de CPU e intervalo de atualização.
- Detalhes dos sensores: modo automático para todos os núcleos lógicos; desative para criar uma lista personalizada de sensores percentuais no gráfico.
- Sensores apenas texto: selecione IDs nativos pesquisando pelo nome ou caminho. Reordene, remova ou renomeie cada sensor. É possível informar o caminho manualmente.
- A seleção básica inclui a versão do kernel, do Plasma, o sistema de janelas, temperaturas média/máxima de CPU e o sensor de ventoinha identificado no equipamento de teste.
- A seleção avançada acrescenta sensores de memória, rede, GPU, NVMe e bateria conforme o catálogo disponível.
- O gráfico tem escala 0–100%; escolha métricas percentuais. Para outras unidades, use os sensores de texto.
- Sensores que não fornecem leituras aparecem como “—”. O conjunto de sensores depende do hardware, drivers e KSystemStats. Leituras de temperatura iguais podem representar sensores compartilhados pelo hardware.

## Licença

GPL-3.0-or-later. Este é um novo applet; não substitui o widget original Simple System Monitor ou o widget nativo de sensor do KDE. O Plasma e o KSystemStats são projetos do KDE. Referências: KDE/libksysguard, KDE/ksystemstats, krumbinet/plasma-simplemonitor6.

## 0.1.1

- Corrige a contagem dos núcleos e mantém a topologia e a última leitura durante pausas de sensores no modo de edição.
- O gráfico principal se adapta à altura disponível, respeitando um tamanho mínimo que mantém os rótulos legíveis.

## 0.1.2

- Identidade SiMA no título padrão e no seletor de widgets. Títulos personalizados continuam preservados.
