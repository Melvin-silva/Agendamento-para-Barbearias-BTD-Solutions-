'use strict';

/*
 * Datas e horas do sistema ficam no horário local da barbearia, como texto
 * 'AAAA-MM-DD HH:MM' (RD-04). O Brasil não tem horário de verão desde 2019,
 * então somar minutos sobre esse texto é seguro.
 */

const REGEX_DATA_HORA = /^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$/;
const REGEX_DATA = /^\d{4}-\d{2}-\d{2}$/;
const REGEX_HORA = /^([01]\d|2[0-3]):[0-5]\d$/;

const pad = (n) => String(n).padStart(2, '0');

function paraMinutos(dataHora) {
  const m = REGEX_DATA_HORA.exec(dataHora);
  if (!m) throw new TypeError(`Data/hora inválida: ${dataHora}`);
  return Date.UTC(+m[1], +m[2] - 1, +m[3], +m[4], +m[5]) / 60000;
}

function deMinutos(minutos) {
  const d = new Date(minutos * 60000);
  return `${d.getUTCFullYear()}-${pad(d.getUTCMonth() + 1)}-${pad(d.getUTCDate())} ` +
    `${pad(d.getUTCHours())}:${pad(d.getUTCMinutes())}`;
}

const somarMinutos = (dataHora, minutos) => deMinutos(paraMinutos(dataHora) + minutos);
const diferencaMinutos = (a, b) => paraMinutos(a) - paraMinutos(b);
const somarDias = (dataISO, dias) => somarMinutos(`${dataISO} 00:00`, dias * 1440).slice(0, 10);

function ehDataHoraValida(valor) {
  if (typeof valor !== 'string' || !REGEX_DATA_HORA.test(valor)) return false;
  // Rejeita datas impossíveis como 2026-02-30 (o Date "corrige" para março).
  return deMinutos(paraMinutos(valor)) === valor;
}

const ehDataValida = (valor) =>
  typeof valor === 'string' && REGEX_DATA.test(valor) && ehDataHoraValida(`${valor} 00:00`);

const ehHoraValida = (valor) => typeof valor === 'string' && REGEX_HORA.test(valor);

function horaParaMinutos(hora) {
  const [h, m] = hora.split(':').map(Number);
  return h * 60 + m;
}

const minutosParaHora = (minutos) => `${pad(Math.floor(minutos / 60))}:${pad(minutos % 60)}`;
const dataDe = (dataHora) => dataHora.slice(0, 10);
const horaDe = (dataHora) => dataHora.slice(11, 16);

/** '2026-09-25 15:00' -> '25/09 às 15:00' */
function formatarDataHoraBR(dataHora) {
  const [, mes, dia] = dataDe(dataHora).split('-');
  return `${dia}/${mes} às ${horaDe(dataHora)}`;
}

/** Hora atual no fuso informado, no formato do sistema. */
function agoraNoFuso(fuso, instante = new Date()) {
  const partes = Object.fromEntries(
    new Intl.DateTimeFormat('en-CA', {
      timeZone: fuso, year: 'numeric', month: '2-digit', day: '2-digit',
      hour: '2-digit', minute: '2-digit', hourCycle: 'h23',
    }).formatToParts(instante).map((p) => [p.type, p.value]),
  );
  return `${partes.year}-${partes.month}-${partes.day} ${partes.hour}:${partes.minute}`;
}

module.exports = {
  paraMinutos, deMinutos, somarMinutos, somarDias, diferencaMinutos,
  ehDataHoraValida, ehDataValida, ehHoraValida,
  horaParaMinutos, minutosParaHora, dataDe, horaDe, formatarDataHoraBR, agoraNoFuso,
};
