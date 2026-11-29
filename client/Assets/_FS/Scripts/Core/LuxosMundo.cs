namespace FS.Core
{
    /// <summary>
    /// Onde cada luxo dos distritos 2-6 (luxo: true em Distritos.*.cs; +Tuning.LuxoPct no preco de venda do distrito) aparece no mundo
    /// depois da compra (WorldView.LuxosDistrito, folha do lote do prazo do Tripo, tools/luxos_prazo29.sh). Pe em y 13,55 = borda de cima
    /// da area andavel: atras da fila, abaixo da rua dos clientes, na tela com a camera no balcao; x fora das colunas de estacao, do
    /// patio (10,5; 13) do Arsenal e da Grand Forge e das placas (12,6; 12,6) e (13,4; 12,4). `Chao` = peca de piso (rua calcada, runas):
    /// no corredor livre entre as fileiras y 6,5 e 9, desenhada por baixo de todo corpo e placa. So decora: nao bloqueia caminho.
    /// ponytail: posicao por id numa tabela; o kit visual do distrito (C-ART-13) pode mover.
    /// </summary>
    public static class LuxosMundo
    {
        public const float Borda = 13.55f;

        public static readonly (string Id, float X, float Y, bool Chao)[] Todos =
        {
            ("estandartes_armeiro", 7.6f, Borda, false), ("rua_calcada", 6.0f, 7.75f, true), ("manequins", 14.2f, Borda, false),
            ("fachada_dourada", 1.9f, Borda, false), ("lanternas_rua", 7.6f, Borda, false), ("fonte_bairro", 11.4f, Borda, false),
            ("flamulas_reais", 7.6f, Borda, false), ("portao_real", 1.9f, Borda, false), ("torre_relogio", 14.3f, Borda, false),
            ("vitrais", 7.6f, Borda, false), ("runas_piso", 6.0f, 7.75f, true), ("observatorio", 11.4f, Borda, false),
            ("vitral_forja", 7.6f, Borda, false), ("praca_sinos", 1.9f, Borda, false), ("estatua_heroi", 14.2f, Borda, false),
        };

        /// <summary>Lugar do luxo `id`; false = luxo sem lugar no mundo (Old Forge: fachada, piso e vitrine sao desenhados pela View).</summary>
        public static bool Lugar(string id, out V2 pos, out bool chao)
        {
            foreach ((string i, float x, float y, bool c) in Todos)
                if (i == id) { pos = new V2(x, y); chao = c; return true; }
            pos = default; chao = false;
            return false;
        }
    }
}
