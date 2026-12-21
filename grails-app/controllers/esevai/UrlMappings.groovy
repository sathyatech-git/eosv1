package esevai

class UrlMappings {

    static mappings = {
        "/$namespace/$controller/$action?/$id?(.$format)?" {}
        "/$controller/$action?/$id?(.$format)?" {
            constraints {
                // apply constraints here
            }
        }

        "/"(controller: 'home', action: 'index')
        "/dashboard"(controller: 'home', action: 'dashboard')
        "/profile"(controller: 'home', action: 'profile')
        "/job-orders"(controller: 'jobOrder', action: 'index')
        "/configuration"(controller: 'configuration', action: 'index')
        "/login"(controller: 'auth', action: 'login')
        "/logout"(controller: 'auth', action: 'logout')
        "/register"(controller: 'user', action: 'register')

        "500"(controller: 'error', action: 'handle')
        "404"(view: '/notFound')
    }
}
