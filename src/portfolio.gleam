// IMPORTS ---------------------------------------------------------------------
//
import gleam/result
import gleam/uri.{type Uri}
import gleam/list
import lustre
import lustre/attribute.{class, href}
import lustre/element.{type Element}
import lustre/element/html
import lustre/effect.{type Effect}
import modem



// MAIN ------------------------------------------------------------------------

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
}

// MODEL -----------------------------------------------------------------------

pub type Route {
  Wibble
  Wobble
}

pub fn init(_) -> #(Route, Effect(Msg)) {
  let route =
    modem.initial_uri()
    |> result.map(fn(uri) { uri.path_segments(uri.path) })
    |> fn(path) {
      case path {
        Ok(["wibble"]) -> Wibble
        Ok(["wobble"]) -> Wobble
        _ -> Wibble
      }
    }

  #(route, modem.init(on_url_change))
}

fn on_url_change(uri: Uri) -> Msg {
  case uri.path_segments(uri.path) {
    ["wibble"] -> OnRouteChange(Wibble)
    ["wobble"] -> OnRouteChange(Wobble)
    _ -> OnRouteChange(Wibble)
  }
}

pub type Msg {
  OnRouteChange(Route)
}

// UPDATE ----------------------------------------------------------------------

fn update(_, msg: Msg) -> #(Route, Effect(Msg)) {
  case msg {
    OnRouteChange(route) -> #(route, effect.none())
  }
}

// VIEW ------------------------------------------------------------------------

fn view(route: Route) -> Element(Msg) {
	let nav_links = [
    NavItem("Home", "/"),
    NavItem("Blog", "/blog"),
    NavItem("About", "/about"),
  ]

  html.div([], [
    navbar("JNA Portfolio", nav_links),


    case route {
      Wibble -> html.h1([], [element.text("You're on wibble")])
      Wobble -> html.h1([], [element.text("You're on wobble")])
    },

    footer(),
  ])
}

pub type NavItem {
  NavItem(label: String, path: String)
}

pub fn navbar(brand: String, items: List(NavItem)) -> Element(msg) {
  html.nav([class("bg-slate-900 text-white px-6 py-4 flex items-center justify-between")], [
    // Brand / Logo
    html.a([href("/"), class("text-xl font-bold tracking-tight")], [
      html.text(brand),
    ]),
    // Navigation Links
    html.ul([class("flex gap-6")],
      list.map(items, fn(item) {
        let active_class = "text-slate-300 hover:text-white transition"

        html.li([], [
          html.a([href(item.path), class(active_class)], [
            html.text(item.label),
          ]),
        ])
      })
    ),
  ])
}

pub fn footer() -> Element(msg) {
	html.footer([class("bg-gray-100 text-gray-600 py-8 mt-auto border-t")], [
    html.div([class("max-w-6xl mx-auto px-4 flex flex-col sm:flex-row justify-between items-center gap-4")], [
      // Copyright-Hinweis
      html.p([class("text-sm")], [
        html.text("© 2026 Meine Gleam App. Alle Rechte vorbehalten."),
      ]),
      // Navigations-Links
      html.nav([class("flex gap-6 text-sm")], [
        html.a([href("/impressum"), class("hover:text-gray-900")], [
          html.text("Impressum"),
        ]),
        html.a([href("/datenschutz"), class("hover:text-gray-900")], [
          html.text("Datenschutz"),
        ]),
        html.a([href("https://github.com"), class("hover:text-gray-900")], [
          html.text("GitHub"),
        ]),
      ]),
    ]),
  ])
}
