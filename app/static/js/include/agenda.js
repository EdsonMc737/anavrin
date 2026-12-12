
document.addEventListener("DOMContentLoaded", function () {

    const elemento = document.getElementById("agenda-calendario");

    if (!elemento || typeof FullCalendar === "undefined") {
        return;
    }

    const modalAgendamento = document.getElementById("modal-agendamento");
    const modalDetalhes = document.getElementById("modal-detalhes-agendamento");

    const formulario = document.getElementById("form-agendamento");
    const formularioStatus = document.getElementById("form-status-agendamento");

    let agendamentoSelecionado = null;

    // Endereços fornecidos pelo Flask através do HTML
    const urlNovoAgendamento = elemento.dataset.urlNovo;
    const urlEditarModelo = elemento.dataset.urlEditar;
    const urlStatusModelo = elemento.dataset.urlStatus;
    const urlEventos = elemento.dataset.urlEventos;

    const calendario = new FullCalendar.Calendar(elemento, {
        initialView: "dayGridMonth",
        locale: "pt-br",
        height: "auto",
        headerToolbar: false,

        buttonText: {
            today: "Hoje",
            month: "Mês",
            week: "Semana",
            day: "Dia"
        },

        events: {
            url: urlEventos,
            extraParams: function () {
                return {
                    terapeuta_id: document.getElementById("filtro-terapeuta").value
                };
            }
        },

        eventClick: function (info) {

            const evento = info.event;
            const propriedades = evento.extendedProps;

            agendamentoSelecionado = evento;

            formularioStatus.action =
                urlStatusModelo.replace("__ID__", encodeURIComponent(evento.id));

            document.getElementById("novo-status-agendamento").value =
                propriedades.status || "agendado";

            document.getElementById("det-cliente").textContent =
                propriedades.cliente_nome || evento.title.split(" - ")[0];

            document.getElementById("det-telefone").textContent =
                propriedades.telefone || "Não informado";

            document.getElementById("det-terapeuta").textContent =
                propriedades.terapeuta || "Não informado";

            document.getElementById("det-tipo").textContent =
                propriedades.tipo || "Não informado";

            document.getElementById("det-data").textContent =
                evento.start.toLocaleDateString("pt-BR");

            const inicio = evento.start.toLocaleTimeString("pt-BR", {
                hour: "2-digit",
                minute: "2-digit"
            });

            const fim = evento.end
                ? evento.end.toLocaleTimeString("pt-BR", {
                    hour: "2-digit",
                    minute: "2-digit"
                })
                : "";

            document.getElementById("det-horario").textContent =
                inicio + (fim ? " até " + fim : "");

            document.getElementById("det-status").textContent =
                propriedades.status || "Não informado";

            document.getElementById("det-observacoes").textContent =
                propriedades.observacoes || "Nenhuma observação";

            modalDetalhes.showModal();
        },

        datesSet: function (info) {
            const titulo = document.getElementById("agenda-periodo");

            if (titulo) {
                titulo.textContent = info.view.title;
            }
        }
    });

    calendario.render();

    // Filtro por terapeuta
    const filtroTerapeuta = document.getElementById("filtro-terapeuta");

    filtroTerapeuta.addEventListener("change", function () {
        calendario.refetchEvents();
    });

    // Navegação do calendário
    document.getElementById("agenda-anterior").addEventListener("click", function () {
        calendario.prev();
    });

    document.getElementById("agenda-proximo").addEventListener("click", function () {
        calendario.next();
    });

    // Visualizações: mês, semana e dia
    document.querySelectorAll(".agenda-view[data-view]").forEach(function (botao) {

        botao.addEventListener("click", function () {

            const visualizacao = {
                month: "dayGridMonth",
                week: "timeGridWeek",
                day: "timeGridDay"
            };

            calendario.changeView(visualizacao[this.dataset.view]);

            document.querySelectorAll(".agenda-view[data-view]").forEach(function (item) {
                item.classList.remove("active");
            });

            this.classList.add("active");
        });

    });

    // Novo agendamento
    document.getElementById("novo-agendamento").addEventListener("click", function () {

        formulario.reset();
        formulario.action = urlNovoAgendamento;

        document.getElementById("titulo-form-agendamento").textContent =
            "Novo agendamento";

        modalAgendamento.showModal();
    });

    // Fechar formulário
    document.getElementById("fechar-modal-agendamento").addEventListener("click", function () {
        modalAgendamento.close();
    });

    // Fechar detalhes
    document.getElementById("fechar-detalhes-agendamento").addEventListener("click", function () {
        modalDetalhes.close();
    });

    // Editar agendamento
    document.getElementById("editar-agendamento").addEventListener("click", function () {

        if (!agendamentoSelecionado) {
            return;
        }

        const evento = agendamentoSelecionado;
        const propriedades = evento.extendedProps;

        formulario.action =
            urlEditarModelo.replace("__ID__", encodeURIComponent(evento.id));

        document.getElementById("titulo-form-agendamento").textContent =
            "Editar agendamento";

        // Seleciona a cliente pelo ID do cadastro
        document.getElementById("ag-cliente").value =
            propriedades.cliente_id || "";

        document.getElementById("ag-telefone").value =
            propriedades.telefone || "";

        document.getElementById("ag-terapeuta").value =
            propriedades.terapeuta_id || "";

        document.getElementById("ag-tipo").value =
            propriedades.tipo || "";

        document.getElementById("ag-data").value =
            evento.startStr.substring(0, 10);

        document.getElementById("ag-inicio").value =
            evento.start.toTimeString().substring(0, 5);

        document.getElementById("ag-fim").value =
            evento.end ? evento.end.toTimeString().substring(0, 5) : "";

        document.getElementById("ag-status").value =
            propriedades.status || "agendado";

        document.getElementById("ag-observacoes").value =
            propriedades.observacoes || "";

        modalDetalhes.close();
        modalAgendamento.showModal();
    });

});
