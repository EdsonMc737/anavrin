
(function () {
    function iniciar() {
        document.querySelectorAll("[data-alternar-senha]").forEach(function (container) {
            const campo = container.querySelector("input");
            const botao = container.querySelector("button");

            if (!campo || !botao || botao.dataset.iniciado) return;

            botao.dataset.iniciado = "true";

            botao.addEventListener("click", function () {
                const visivel = campo.type === "text";

                campo.type = visivel ? "password" : "text";
                botao.textContent = visivel ? "Mostrar" : "Ocultar";

                botao.setAttribute(
                    "aria-label",
                    visivel ? "Mostrar senha" : "Ocultar senha"
                );
            });
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", iniciar);
    } else {
        iniciar();
    }
})();
