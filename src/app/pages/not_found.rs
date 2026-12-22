use leptos::prelude::*;
use leptos_router::components::A;

#[component]
pub fn NotFound() -> impl IntoView {
    view! {
        <section class="pt-8">
            <h1 class="text-2xl font-bold">"Page not found"</h1>
            <p class="mt-4">"That address does not lead anywhere on this site."</p>
            <p class="mt-4">
                <A href="/" attr:class="text-blue-600 underline hover:text-blue-800 visited:text-indigo-600">"Back to the home page"</A>
            </p>
        </section>
    }
}
