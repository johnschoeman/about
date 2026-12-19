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
        </div>
    }
}
