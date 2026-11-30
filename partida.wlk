import menu.*
import fondo.*
import nivel.*
import obstaculo.*
import pickup.*
import animacion.*
import wollok.game.*

class Partida {
    const property personaje
    var puntos = 0
    var nivel = nivel1
    var property puntajeARestarPorObs = 10

    const etiquetaPuntos = new TextoEstatico (
        position = game.at(game.width() - 3, game.height() - 1), 
        image = "textos/puntos.png"
    )
    const marcador = new TextoDinamico(
        position = game.at(game.width() - 2, game.height() - 1), 
        text = "0"
    )

    const musica = game.sound("musica_juego.ogg")

    method iniciar() {
        game.clear()
        fondo.iniciar(nivel.animacionFondo())
        game.addVisual(etiquetaPuntos)
        game.addVisual(marcador)
        personaje.iniciar()
        
        generadorDeObstaculos.iniciar(
            { nivel.imagenesObstaculosTerrestres().anyOne() },
            { nivel.imagenesObstaculosAereos().anyOne() },
            { puntosGanados => self.sumar(puntosGanados) }
        )
        generadorDePickUps.iniciarP()

        game.onCollideDo(personaje, { objeto =>
            objeto.colisionar(self)
        })

        musica.shouldLoop(true)
        game.schedule(500, { musica.play() })
    }

    method cambiarPuntajeARestarPorObs(puntaje) {
        puntajeARestarPorObs = puntaje
    }

    method puntos() {
        return puntos
    }

    method sumar(cantidad) {
        puntos = puntos + cantidad
        self.actualizarMarcador()
        if (nivel.superado(puntos)) {
            self.pasarDeNivel()
        }
    }

    method restar(cantidad) {
        self.validarPuntos(cantidad)
        puntos = puntos - cantidad
        self.actualizarMarcador()
    }

    method validarPuntos(cantidad) {
        if (puntos - cantidad < 0) {
            self.perder()
        }
    }

    method actualizarMarcador() {
        marcador.text(puntos.toString())
    }

    method manejarCambioNivel(animacionTransicion) {
        generadorDeObstaculos.detener()
        animacionTransicion.accionFinal({ self.comenzarNivel() })
        fondo.mostrar(animacionTransicion)
        nivel = nivel.siguiente()
    }

    method pasarDeNivel() {
        nivel.terminar(self)
    }

    method comenzarNivel(){
        generadorDeObstaculos.activar()
        fondo.mostrar(nivel.animacionFondo())
    }

    method ganar() {
        self.terminar(new Animacion(carpeta = "extras/ganaste", nombre = "fondo", cantidad = 8), "textos/ganaste.png", game.sound("sonido_victoria.wav"))
    }

    method perder() {
        self.terminar(new Animacion(carpeta = "extras/game-over", nombre = "fondo", cantidad = 8), "textos/game_over.png", game.sound("sonido_derrota.wav"))
    }

    method terminar(animacion, imagenMensaje, sonidoFinal) {
        musica.stop()
        game.clear()
        fondo.iniciar(animacion)
        game.addVisual(new TextoEstatico(position = game.at(4, 3), image = imagenMensaje))
        sonidoFinal.play()
        game.schedule(3000, { game.stop() })
    }
}
