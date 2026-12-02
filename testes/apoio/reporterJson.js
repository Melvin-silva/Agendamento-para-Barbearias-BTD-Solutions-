'use strict';

const fs = require('node:fs');

/** Reporter do Jest que grava o resultado completo em JSON (caminho na variável JEST_RESULTADO_JSON). */
class ReporterJson {
  onRunComplete(_contextos, resultado) {
    const destino = process.env.JEST_RESULTADO_JSON;
    if (!destino) return;
    fs.writeFileSync(destino, JSON.stringify({
      numTotalTestSuites: resultado.numTotalTestSuites,
      numPassedTestSuites: resultado.numPassedTestSuites,
      numTotalTests: resultado.numTotalTests,
      numPassedTests: resultado.numPassedTests,
      numFailedTests: resultado.numFailedTests,
      testResults: resultado.testResults.map((arquivo) => ({
        name: arquivo.testFilePath,
        startTime: arquivo.perfStats.start,
        endTime: arquivo.perfStats.end,
        assertionResults: arquivo.testResults.map((t) => ({
          ancestorTitles: t.ancestorTitles, title: t.title, status: t.status, duration: t.duration,
        })),
      })),
    }));
  }
}

module.exports = ReporterJson;
