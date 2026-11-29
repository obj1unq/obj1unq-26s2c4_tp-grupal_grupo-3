import personaje.*
import partida.*
import animacion.*
import fondo.*
import wollok.game.*

object menu {
    const animacionMenu = new Animacion(carpeta = "extras/menu", nombre = "fondo", cantidad = 8)
    const personajes = [personaje1, personaje2, personaje3]
    var numeroElegido = 0
    

    method mostrar() {
        fondo.iniciar(animacionMenu)
        personajes.forEach({ personaje => personaje.mostrarEnMenu() })
        game.addVisual(titulo)
        game.addVisual(ayudaElegir)
        game.addVisual(ayudaJugar)
        game.addVisual(cursor)
        self.controles()
    }

    method controles() {
        keyboard.right().onPressDo({ self.elegirSiguiente() })
        keyboard.left().onPressDo({ self.elegirAnterior() })
        keyboard.enter().onPressDo({ juego.iniciar(self.elegido()) })
    }

    method elegido() = personajes.get(numeroElegido)

    method elegir(numero) {
        numeroElegido = numero
    }

    method elegirSiguiente() {
        self.elegir((numeroElegido + 1) % personajes.size())
    }

    method elegirAnterior() {
        self.elegir((numeroElegido - 1 + personajes.size()) % personajes.size())
    }
}

class TextoDinamico {
    const position
    var property text

    method position() {
        return position
    }
}

class TextoEstatico {
    const position
    var property image

     method position() {
        return position
    }
}

// Textos del menu
const titulo = new TextoEstatico(
    position = game.at(game.width() / 2, 4),
    image = "textos/titulo.png"
)

const ayudaElegir = new TextoEstatico(
    position = game.at(game.width() / 2, 0),
    image = "textos/ayuda_elegir.png"
)

const ayudaJugar = new TextoEstatico(
    position = game.at(game.width() / 2, 0),
    image = "textos/ayuda_jugar.png"
)

// Marca debajo del personaje elegido
object cursor {
    method position() = menu.elegido().position().down(1)
    method text() = "^"
    method textColor() = "FFFFFF"
}

object juego {
    var partida = null


    method iniciar(personajeElegido) {
        const musicaJuego = game.sound("musica_juego.ogg")
        partida = new Partida(personaje = personajeElegido)
        partida.iniciar()
        musicaJuego.shouldLoop(true)
        game.schedule(500, {musicaJuego.play()})
    }
}

