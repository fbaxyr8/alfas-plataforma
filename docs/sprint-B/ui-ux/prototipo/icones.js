/* Iconografia ALFAS (guia de estilo, US_B003): ícones de linha 24×24, traço de 2 px, cantos
   arredondados e cor herdada do texto (currentColor). Este ficheiro insere os símbolos na página,
   para que funcionem também ao abrir o protótipo diretamente do disco. */
(function () {
  var ICONES = {
    coracao: '<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10z"/>',
    maca: '<path d="M12 7c-1.5-1.2-4-1.4-5.6.2C4.6 9 5 13 7 16.5 8.3 18.8 10 20 12 19c2 1 3.7-.2 5-2.5 2-3.5 2.4-7.5.6-9.3C16 5.6 13.5 5.8 12 7z"/><path d="M12 7c0-2 1-3.5 3-4"/>',
    mente: '<circle cx="12" cy="12" r="9"/><path d="M8.5 14.5a4.5 4.5 0 0 0 7 0M9 9.5h.01M15 9.5h.01"/>',
    lua: '<path d="M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5z"/>',
    atividade: '<path d="M3 12h4l3-7 4 14 3-7h4"/>',
    utilizador: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
    utilizadores: '<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20a6.5 6.5 0 0 1 13 0M16 4.5a3.5 3.5 0 0 1 0 7M18 14a6.5 6.5 0 0 1 3.5 6"/>',
    pesquisa: '<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>',
    estrela: '<path d="M12 3l2.8 5.8 6.2.8-4.5 4.4 1.1 6.3-5.6-3-5.6 3 1.1-6.3L3 9.6l6.2-.8z"/>',
    certo: '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    relogio: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    calendario: '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 10h18M8 3v4M16 3v4"/>',
    play: '<path d="M8 5.5v13l11-6.5z"/>',
    ficheiro: '<path d="M6 3h8l5 5v13H6z"/><path d="M14 3v5h5"/>',
    cadeado: '<rect x="5" y="10" width="14" height="11" rx="2"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/>',
    email: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3.5 6.5l8.5 6 8.5-6"/>',
    menu: '<path d="M4 7h16M4 12h16M4 17h16"/>',
    grafico: '<path d="M3 21h18M6 17v-6M11 17V6M16 17v-9"/>',
    livro: '<path d="M4 5a2 2 0 0 1 2-2h13v16H6a2 2 0 0 0-2 2z"/><path d="M4 21a2 2 0 0 1 2-2h13"/>',
    medalha: '<circle cx="12" cy="9" r="6"/><path d="M8.5 14l-1.5 7 5-3 5 3-1.5-7"/>',
    seta: '<path d="M9 6l6 6-6 6"/>',
    voltar: '<path d="M19 12H5M11 6l-6 6 6 6"/>',
    fechar: '<path d="M6 6l12 12M18 6L6 18"/>',
    alerta: '<circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5M12 16.5h.01"/>',
    info: '<circle cx="12" cy="12" r="9"/><path d="M12 11v5.5M12 7.5h.01"/>',
    transferir: '<path d="M12 4v11M7 10l5 5 5-5M5 20h14"/>',
    editar: '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>',
    mais: '<path d="M12 5v14M5 12h14"/>',
    sair: '<path d="M9 21H5V3h4M16 17l5-5-5-5M21 12H9"/>',
    painel: '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>',
    escudo: '<path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z"/>',
    filtro: '<path d="M3 5h18l-7 8v6l-4 2v-8z"/>',
    sino: '<path d="M6 16v-5a6 6 0 0 1 12 0v5l2 2H4z"/><path d="M10 20a2 2 0 0 0 4 0"/>',
    video: '<rect x="3" y="6" width="13" height="12" rx="2"/><path d="M16 10l5-3v10l-5-3z"/>',
    idioma: '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3.5 3 14.5 0 18M12 3c-3 3.5-3 14.5 0 18"/>',
    olho: '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
    lixo: '<path d="M4 7h16M9 7V4h6v3M6 7l1 14h10l1-14"/>'
  };
  var svg = '<svg xmlns="http://www.w3.org/2000/svg" style="display:none" aria-hidden="true">';
  Object.keys(ICONES).forEach(function (nome) {
    svg += '<symbol id="i-' + nome + '" viewBox="0 0 24 24">' + ICONES[nome] + '</symbol>';
  });
  document.body.insertAdjacentHTML('afterbegin', svg + '</svg>');
  window.ALFAS_ICONES = Object.keys(ICONES);
})();
