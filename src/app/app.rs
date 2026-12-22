use leptos::prelude::*;
use leptos_router::components::*;
use leptos_router::path;

use crate::app::footer::Footer;
use crate::app::header::Header;
use crate::app::pages::blog::Blog;
use crate::app::pages::blog::BlogPostView;
use crate::app::pages::doodles::Doodles;
use crate::app::pages::doodles::increment_doodle::IncrementDoodle;
use crate::app::pages::home::home::Home;
use crate::app::pages::not_found::NotFound;
use crate::app::pages::resume::ResumePage;
use crate::app::pages::work_history::WorkHistory;

#[component]
pub fn App() -> impl IntoView {
    view! {
        <Router>
            <main class="flex flex-col justify-between h-screen overflow-y-scroll text-lg">
                <Header />

                <div class="w-full max-w-3xl px-4 sm:px-8 pb-12 mx-auto mb-auto">
                    <Routes fallback=NotFound>
                        <Route path=path!("/") view=Home/>
                        <Route path=path!("/about") view=|| view! { <Redirect path="/blog" /> }/>
                        <Route path=path!("/blog") view=Blog/>
                        <Route path=path!("/blog/:slug") view=BlogPostView/>
                        <Route path=path!("/doodles") view=Doodles/>
                        <Route path=path!("/doodles/increment") view=IncrementDoodle/>
                        <Route path=path!("/work_history") view=WorkHistory/>
                        <Route path=path!("/resume") view=ResumePage/>
                    </Routes>
                </div>

                <Footer />
            </main>
        </Router>
    }
}
