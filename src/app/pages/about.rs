use leptos::prelude::*;

#[component]
pub fn About() -> impl IntoView {
    view! {
        <div>
            <h1 class="text-6xl font-black text-gray-900">"about"</h1>

            <div class="mt-8">
                <h2 class="text-4xl font-black text-gray-900">"writing and talks"</h2>

                <a
                    class="mt-4 text-lg text-blue-600 underline hover:text-blue-800 visited:text-indigo-600"
                    href="https://thoughtbot.com/blog/structure-for-styling-in-react-native"
                >
                    "React Native Styling: Structure for Style Organization"
                </a>
                <p class="mt-0 text-sm text-gray-700">"blog post"</p>

                <a
                    class="mt-4 text-blue-600 underline hover:text-blue-800 visited:text-indigo-600"
                    href="https://www.youtube.com/watch?v=toSedSFnzOE"
                >
                    "Sprinkles of Functional Programming"
                </a>
                <p class="text-sm text-gray-700">"rails conf 2019"</p>
            </div>
        </div>
    }
}
