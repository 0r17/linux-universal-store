from PySide6.QtCore import QObject, Slot, Signal, QUrl, QThread, Qt
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
import subprocess, sys, shutil

class InstallerWorker(QThread):
    progress = Signal(str, int)  # nome, percent
    finished = Signal(str, bool)  # nome, success

    def __init__(self, pkg_name, backend):
        super().__init__()
        self.pkg_name = pkg_name
        self.backend = backend

    def run(self):
        # Simula progresso; aqui é onde chamarias apt/pacman/flatpak via polkit
        for p in range(0, 101, 10):
            self.msleep(150)
            self.progress.emit(self.pkg_name, p)
        # Simula sucesso
        self.finished.emit(self.pkg_name, True)

class Backend(QObject):
    installStarted = Signal(str)
    installProgress = Signal(str, int)
    installFinished = Signal(str, bool)

    def __init__(self):
        super().__init__()
        self._threads = {}

    @Slot(str)
    def install_package(self, pkg_name):
        # Validação simples
        if not pkg_name.isidentifier():
            self.installFinished.emit(pkg_name, False)
            return
        self.installStarted.emit(pkg_name)
        worker = InstallerWorker(pkg_name, self)
        worker.progress.connect(self.installProgress.emit)
        worker.finished.connect(self.installFinished.emit)
        self._threads[pkg_name] = worker
        worker.start()

if __name__ == "__main__":
    app = QGuiApplication(sys.argv)
    engine = QQmlApplicationEngine()

    backend = Backend()
    engine.rootContext().setContextProperty("backend", backend)

    engine.load(QUrl("main.qml"))
    if not engine.rootObjects():
        sys.exit(-1)
    sys.exit(app.exec())

