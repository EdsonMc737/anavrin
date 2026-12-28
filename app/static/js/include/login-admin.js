(function () {
    function configurarBotaoSenha() {
        const campoSenha = document.getElementById("senha");
        const botaoSenha = document.getElementById("alternar-senha");

        if (!campoSenha || !botaoSenha) return;

        botaoSenha.addEventListener("click", function () {
            const senhaVisivel = campoSenha.type === "text";

            campoSenha.type = senhaVisivel ? "password" : "text";
            botaoSenha.textContent = senhaVisivel ? "Mostrar" : "Ocultar";

            botaoSenha.setAttribute(
                "aria-label",
                senhaVisivel ? "Mostrar senha" : "Ocultar senha"
            );
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", configurarBotaoSenha);
    } else {
        configurarBotaoSenha();
    }
})();