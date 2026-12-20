use leptos::prelude::*;

use super::blog_posts::all_posts;

#[component]
pub fn Blog() -> impl IntoView {
    let posts = all_posts();

    view! {
        <div>
            <h1 class="text-6xl font-black text-gray-900">"blog"</h1>

            <ul class="mt-8">
                {posts
                    .into_iter()
                    .map(|post| {
                        let href = format!("/blog/{}", post.slug);
                        let tags = post.tags.iter().map(|tag| {
                            view! {
                                <span class="text-xs text-gray-500">{*tag}</span>
                            }
                        }).collect_view();
                        view! {
                            <li class="flex flex-row items-baseline gap-4 mt-4">
                                <span class="text-sm text-gray-500">{post.date}</span>
                                <div class="flex flex-row items-baseline gap-2 flex-wrap">
                                    <a
                                        class="text-xl text-blue-600 underline hover:text-blue-800 visited:text-indigo-600"
                                        href=href
                                    >
                                        {post.title}
                                    </a>
                                    <div class="flex flex-row gap-1.5">
                                        {tags}
                                    </div>
                                </div>
                            </li>
                        }
                    })
                    .collect_view()}
            </ul>

            <div class="mt-12">
                <h2 class="text-4xl font-black text-gray-900">"writing and talks"</h2>

                <a
                    class="block mt-4 text-lg text-blue-600 underline hover:text-blue-800 visited:text-indigo-600"
                    href="https://thoughtbot.com/blog/structure-for-styling-in-react-native"
                >
                    "React Native Styling: Structure for Style Organization"
                </a>
                <p class="mt-0 text-sm text-gray-700">"blog post"</p>

                <a
                    class="block mt-4 text-lg text-blue-600 underline hover:text-blue-800 visited:text-indigo-600"
                    href="https://www.youtube.com/watch?v=toSedSFnzOE"
                >
                    "Sprinkles of Functional Programming"
                </a>
                <p class="mt-0 text-sm text-gray-700">"rails conf 2019"</p>
            </div>
        </div>
    }
}
