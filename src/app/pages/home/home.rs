use leptos::prelude::*;
use leptos_router::components::A;

use super::ortho_board_doodle::OrthoBoardDoodle;

#[component]
pub fn Home() -> impl IntoView {
    view! {
        <div>
            <h1 class="text-4xl sm:text-8xl font-black text-gray-900">"hello!"</h1>

            <p class="mt-4 sm:mt-8 text-gray-900">
                "I'm a software engineer with expertise in full stack web development."
            </p>

            <p class="mt-6 text-gray-900">
                "Professionally, I spend most of my time building digital products and helping teams develop better software practices. "
                "I have also contributed as a designer, project manager, technical team lead, and people manager (not all at the same time)."
            </p>

            <p class="mt-6 text-gray-900">
                "My favorite tools are Effect-TS and Rust, but I've used Python, Ruby, and TypeScript "
                "with tools like React, Rails, and Django."
            </p>

            <p class="mt-6 text-gray-900">
                "I'm currently a Gen AI Tools Specialist at Evolv, helping engineering teams adopt AI coding tools safely and effectively. "
                "Outside work I explore Rust, Nix, and higher-level mathematics, most recently Real Analysis at MIT. "
                "This site is written in Rust with Leptos and compiled to WebAssembly."
            </p>

            <p class="mt-6 text-gray-900">
                "Open to collaborating on interesting projects and discussing opportunities with teams "
                "who value craftsmanship and thoughtful engineering. "
                "See my "
                <A href="/resume" attr:class="text-green-600 underline hover:text-green-800 visited:text-green-700">"resume"</A>
                " or my "
                <A href="/work_history" attr:class="text-green-600 underline hover:text-green-800 visited:text-green-700">"work history"</A>
                "."
            </p>

            <div class="mt-24">
                <OrthoBoardDoodle />
            </div>
        </div>
    }
}
