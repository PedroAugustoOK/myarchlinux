.pragma library

const categories = [
    { label: qsTr("Recentes"), icon: "\uefd6", entries: [] },
    { label: qsTr("Rostos"), icon: "\uea22", entries: [
        ["😀", qsTr("Sorriso"), "feliz grin smile"],
        ["😃", qsTr("Sorriso aberto")],
        ["😄", qsTr("Sorriso com olhos alegres")],
        ["😁", qsTr("Sorriso radiante")],
        ["😆", qsTr("Riso de olhos fechados")],
        ["😅", qsTr("Sorriso nervoso"), "suor"],
        ["😂", qsTr("Lágrimas de alegria"), "riso laugh"],
        ["🙂", qsTr("Sorriso discreto")],
        ["🙃", qsTr("Rosto de cabeça para baixo")],
        ["😉", qsTr("Piscada"), "wink"],
        ["😊", qsTr("Sorriso tímido")],
        ["😇", qsTr("Rosto com auréola")],
        ["🥰", qsTr("Rosto com corações"), "coração amor"],
        ["😍", qsTr("Olhos de coração"), "amor love"],
        ["😘", qsTr("Beijo"), "amor kiss"],
        ["😋", qsTr("Saboreando comida")],
        ["😛", qsTr("Língua de fora")],
        ["😜", qsTr("Piscada com língua de fora")],
        ["🤪", qsTr("Rosto brincalhão")],
        ["🤗", qsTr("Abraço"), "hug"],
        ["🤭", qsTr("Riso escondido")],
        ["🤫", qsTr("Silêncio"), "quiet"],
        ["🤔", qsTr("Pensativo"), "pensando think"],
        ["🤐", qsTr("Boca fechada")],
        ["🤨", qsTr("Sobrancelha levantada")],
        ["😐", qsTr("Rosto neutro")],
        ["😑", qsTr("Rosto sem expressão")],
        ["😮", qsTr("Surpresa")],
        ["🙄", qsTr("Revirando os olhos")],
        ["😬", qsTr("Careta")],
        ["😴", qsTr("Dormindo"), "sono sleep"],
        ["😢", qsTr("Triste"), "choro sad"],
        ["😭", qsTr("Chorando"), "tristeza cry"],
        ["😎", qsTr("Óculos escuros"), "cool"],
        ["🤩", qsTr("Olhos de estrela")]
    ] },
    { label: qsTr("Natureza"), icon: "\uea35", entries: [
        ["🐱", qsTr("Gato"), "felino cat"],
        ["🐶", qsTr("Cachorro"), "cão dog"],
        ["🐧", qsTr("Pinguim"), "linux tux penguin"],
        ["🦋", qsTr("Borboleta")],
        ["🌱", qsTr("Broto"), "planta muda seedling"],
        ["🌻", qsTr("Girassol")],
        ["🌙", qsTr("Lua crescente"), "noite moon"]
    ] },
    { label: qsTr("Comida"), icon: "\ue56c", entries: [
        ["🍎", qsTr("Maçã"), "fruta apple"],
        ["🍕", qsTr("Pizza")],
        ["🍔", qsTr("Hambúrguer")],
        ["🍰", qsTr("Fatia de bolo")],
        ["☕", qsTr("Café"), "bebida coffee"],
        ["🍵", qsTr("Chá")],
        ["🍿", qsTr("Pipoca")]
    ] },
    { label: qsTr("Viagem"), icon: "\ueff7", entries: [
        ["🚗", qsTr("Carro"), "car"],
        ["🚲", qsTr("Bicicleta")],
        ["🚆", qsTr("Trem")],
        ["✈️", qsTr("Avião"), "voo plane"],
        ["🚀", qsTr("Foguete"), "espaço rocket"],
        ["⛵", qsTr("Veleiro")],
        ["🏕️", qsTr("Acampamento")]
    ] },
    { label: qsTr("Objetos"), icon: "\ue90f", entries: [
        ["💡", qsTr("Lâmpada"), "ideia bulb"],
        ["💻", qsTr("Notebook"), "computador laptop"],
        ["⌨️", qsTr("Teclado"), "keyboard"],
        ["🎧", qsTr("Fones de ouvido"), "áudio headphones"],
        ["📷", qsTr("Câmera"), "foto"],
        ["🔋", qsTr("Bateria"), "energia battery"],
        ["📚", qsTr("Livros")]
    ] },
    { label: qsTr("Símbolos"), icon: "\ue87e", entries: [
        ["❤️", qsTr("Coração vermelho"), "amor heart"],
        ["💜", qsTr("Coração roxo"), "lavanda heart"],
        ["⚠️", qsTr("Atenção"), "aviso warning"],
        ["✅", qsTr("Marca de seleção"), "ok check"],
        ["❌", qsTr("Marca de erro"), "x"],
        ["✨", qsTr("Brilhos"), "sparkles"],
        ["♻️", qsTr("Reciclagem")]
    ] },
    { label: qsTr("Bandeiras"), icon: "\uf0c6", entries: [
        ["🇧🇷", qsTr("Brasil"), "br brazil"],
        ["🇵🇹", qsTr("Portugal"), "pt"],
        ["🇦🇷", qsTr("Argentina"), "ar"],
        ["🇯🇵", qsTr("Japão"), "jp japan"],
        ["🏳️", qsTr("Bandeira branca")],
        ["🏁", qsTr("Bandeira quadriculada")]
    ] }
]

const catalog = categories.reduce((entries, category) => entries.concat(category.entries), [])

function searchText(text) {
    return text.trim().toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
}
