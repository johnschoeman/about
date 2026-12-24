use leptos::prelude::*;

use super::blog_posts::all_posts;

struct ExternalEntry {
    date: &'static str,
    title: &'static str,
    href: &'static str,
    label: &'static str,
}

fn external_entries() -> Vec<ExternalEntry> {
    let mut entries = vec![
        ExternalEntry {
            date: "2019-03-18",
            title: "React Native Styling: Structure for Style Organization",
            href: "https://thoughtbot.com/blog/structure-for-styling-in-react-native",
            label: "blog post",
        },
        ExternalEntry {
            date: "2019-05-25",
            title: "Sprinkles of Functional Programming",
            href: "https://www.youtube.com/watch?v=toSedSFnzOE",
            label: "rails conf 2019",
        },
    ];
    entries.sort_by(|a, b| b.date.cmp(a.date));
    entries
}

#[component]
fn BlogEntry(
    date: &'static str,
    title: &'static str,
    href: String,
    tags: Vec<&'static str>,
) -> impl IntoView {
    let tags = tags
        .into_iter()
        .map(|tag| view! { <span class="text-xs text-gray-500">{tag}</span> })
        .collect_view();
    view! {
        <li class="flex flex-col mt-4 sm:flex-row sm:items-baseline sm:gap-4">
            <span class="text-sm text-gray-500 whitespace-nowrap shrink-0">{date}</span>
            <div class="flex flex-row items-baseline gap-2 flex-wrap min-w-0">
                <a
                    class="text-xl text-green-600 underline hover:text-green-800 visited:text-green-700"
                    href=href
                >
                    {title}
                </a>
                <div class="flex flex-row gap-1.5">{tags}</div>
            </div>
        </li>
    }
}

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
                        view! {
                            <BlogEntry
                                date=post.date
                                title=post.title
                                href=format!("/blog/{}", post.slug)
                                tags=post.tags
                            />
                        }
                    })
                    .collect_view()}
            </ul>

            <div class="mt-12">
                <h2 class="text-4xl font-black text-gray-900">"writing and talks"</h2>

                <ul class="mt-8">
                    {external_entries()
                        .into_iter()
                        .map(|entry| {
                            view! {
                                <BlogEntry
                                    date=entry.date
                                    title=entry.title
                                    href=entry.href.to_string()
                                    tags=vec![entry.label]
                                />
                            }
                        })
                        .collect_view()}
                </ul>
            </div>
        </div>
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn external_entries_are_dated_and_newest_first() {
        let entries = external_entries();
        assert!(entries.iter().all(|e| e.date.len() == 10));
        assert!(entries.windows(2).all(|w| w[0].date >= w[1].date));
    }
}
