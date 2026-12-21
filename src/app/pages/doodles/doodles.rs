use leptos::prelude::*;

#[component]
pub fn Doodles() -> impl IntoView {
    let doodles = vec![
        ("increment", "/doodles/increment", "Sep 2025"),
        (
            "triangle subdivision",
            "https://boring-hypatia-5625e0.netlify.app/doodles/triangle_subdivision/",
            "Aug 2025",
        ),
        (
            "modular",
            "https://clinquant-chebakia-3013c1.netlify.app/modular_times_table/",
            "Jul 2025",
        ),
        (
            "black sheep",
            "https://clinquant-chebakia-3013c1.netlify.app/black_sheep_jump/",
            "Jul 2025",
        ),
        (
            "lock puzzle",
            "https://clinquant-chebakia-3013c1.netlify.app/lock_puzzle/",
            "Jun 2025",
        ),
        (
            "squares",
            "https://clinquant-chebakia-3013c1.netlify.app/squares/",
            "Jun 2025",
        ),
        (
            "dots",
            "https://clinquant-chebakia-3013c1.netlify.app/dots/",
            "May 2025",
        ),
        (
            "recaman",
            "https://clinquant-chebakia-3013c1.netlify.app/recaman/",
            "May 2025",
        ),
        (
            "bpad",
            "https://boring-hypatia-5625e0.netlify.app/doodles/b_pad/",
            "Apr 2025",
        ),
        (
            "tic tac toe",
            "https://boring-hypatia-5625e0.netlify.app/doodles/tic_tac_toe/",
            "Apr 2025",
        ),
        (
            "solar system 2",
            "https://boring-hypatia-5625e0.netlify.app/doodles/solar_system_2/",
            "Mar 2025",
        ),
        (
            "asteroids",
            "https://boring-hypatia-5625e0.netlify.app/doodles/asteroids/",
            "Mar 2025",
        ),
        (
            "tree",
            "https://boring-hypatia-5625e0.netlify.app/doodles/tree/",
            "Feb 2025",
        ),
        (
            "solar system",
            "https://boring-hypatia-5625e0.netlify.app/doodles/solar_system/",
            "Jan 2025",
        ),
        (
            "mandlebrot",
            "https://boring-hypatia-5625e0.netlify.app/doodles/mandlebrot/",
            "Jan 2025",
        ),
        (
            "koch curve",
            "https://boring-hypatia-5625e0.netlify.app/doodles/koch_curve/",
            "Dec 2024",
        ),
        (
            "mirror primes",
            "https://boring-hypatia-5625e0.netlify.app/doodles/mirror_primes/",
            "Dec 2024",
        ),
    ];

    let length = doodles.len();

    view! {
        <div>
            <h1 class="text-6xl font-black text-gray-900">"doodles"</h1>
            <p class="mt-2 text-sm text-gray-700">"a collection of programming 'doodles'"</p>

            <ul class="mt-8">
                {doodles
                    .into_iter()
                    .enumerate()
                    .map(|(idx, (label, url, date))| {
                        let idx_str = format!("{:02}", length - idx - 1);
                        view! {
                            <li class="flex flex-row items-center mt-8">
                                <p class="w-12 shrink-0 h-full text-2xl font-bold text-gray-500 align-middle">
                                    {idx_str}
                                </p>
                                <div class="flex flex-col min-w-0 sm:flex-row sm:items-baseline sm:gap-4">
                                    <a
                                        class="text-2xl text-blue-600 underline hover:text-blue-800 visited:text-indigo-600"
                                        href={url}
                                    >
                                        {label}
                                    </a>
                                    <span class="text-sm text-gray-500 whitespace-nowrap">{date}</span>
                                </div>
                            </li>
                        }
                    })
                    .collect_view()}
            </ul>
        </div>
    }
}
