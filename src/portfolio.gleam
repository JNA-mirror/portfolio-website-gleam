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
  Programming
  Art2d
  Art3d
}

pub fn init(_) -> #(Route, Effect(Msg)) {
  let route =
    modem.initial_uri()
    |> result.map(fn(uri) { uri.path_segments(uri.path) })
    |> fn(path) {
      case path {
        Ok(["Programming"]) -> Programming
        Ok(["Art2d"]) -> Art2d
        Ok(["Art3d"]) -> Art3d
        _ -> Programming
      }
    }

  #(route, modem.init(on_url_change))
}

fn on_url_change(uri: Uri) -> Msg {
  case uri.path_segments(uri.path) {
    ["Programming"] -> OnRouteChange(Programming)
    ["Art2d"] -> OnRouteChange(Art2d)
    ["Art3d"] -> OnRouteChange(Art3d)
    _ -> OnRouteChange(Programming)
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

  let route_links = [
     NavItem("Programming", "/Programming"),
     NavItem("Drawing and 2d Art", "/Art2d"),
     NavItem("Modelling, Shading and 3d Art", "/Art3d"),
   ]

  html.div([], [
    navbar("JNA Portfolio", nav_links),

    hero_section(
          "Portfolio Medienproduktion",
          "Exzelenz vom Design bis zum Code und darüber hinaus. Kunst und Entwiccklung vereint.",
          "/Bildschirmfoto vom 2025-06-25 22-42-05.png",
          "Logo",
        ),

    navbar("Redirect", route_links),

    case route {
      Programming -> html.h1([], [element.text("You're on Programming")])
      Art2d -> html.h1([], [element.text("You're on 2d Art")])
      Art3d -> html.h1([], [element.text("You're on 3d Art")])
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


pub fn hero_section(
  title: String,
  subtitle: String,
  image_url: String,
  image_alt: String,
) -> Element(msg) {
  html.section(
    [class("hero-container bg-slate-50 py-16 px-6 lg:px-16")],
    [
      html.div(
        [
          class(
            "max-w-7xl mx-auto grid grid-cols-1 lg:grid-cols-2 gap-12 items-center",
          ),
        ],
        [
          // Linke Spalte: Hero-Bild
          html.div([class("hero-image-wrapper")], [
            html.img([
              attribute.src(image_url),
              attribute.alt(image_alt),
              class(
                "w-full h-auto rounded-2xl shadow-xl object-cover aspect-[4/3]",
              ),
            ]),
          ]),
          // Rechte Spalte: Text & Call-to-Action
          html.div([class("hero-content space-y-6")], [
            html.h1(
              [
                class(
                  "text-4xl sm:text-5xl font-extrabold tracking-tight text-slate-900",
                ),
              ],
              [html.text(title)],
            ),
            html.p([class("text-lg text-slate-600 leading-relaxed")], [
              html.text(subtitle),
            ]),

          ]),

        ],
      ),
    ],
  )
}
