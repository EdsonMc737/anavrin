
document.addEventListener("DOMContentLoaded", function () {

    const inputFotos = document.getElementById("fotos_ensaio");
    const container = document.getElementById("privacidade_novas_fotos");

    if (!inputFotos || !container) return;

    inputFotos.addEventListener("change", function () {

        container.innerHTML = "";

        Array.from(inputFotos.files).forEach((arquivo, indice) => {

            const campo = document.createElement("div");
            campo.className = "photo-privacy";

            const label = document.createElement("label");
            label.textContent = arquivo.name;
            label.htmlFor = `privacidade_nova_foto_${indice}`;

            const select = document.createElement("select");
            select.id = `privacidade_nova_foto_${indice}`;
            select.name = `privacidade_nova_foto_${indice}`;

            const publica = document.createElement("option");
            publica.value = "publica";
            publica.textContent = "Pública";

            const privada = document.createElement("option");
            privada.value = "privada";
            privada.textContent = "Privada";

            select.appendChild(publica);
            select.appendChild(privada);

            campo.appendChild(label);
            campo.appendChild(select);

            container.appendChild(campo);
        });

    });

});
