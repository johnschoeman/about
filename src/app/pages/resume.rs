use leptos::prelude::*;
use serde::Deserialize;

const MASTER: &str = include_str!("../../../resume/master.toml");

const LINK: &str = "text-green-600 underline hover:text-green-800 visited:text-green-700";

#[derive(Deserialize)]
struct Resume {
    name: String,
    headline: String,
    location: String,
    summary: String,
    links: Links,
    skills: Vec<SkillGroup>,
    companies: Vec<Company>,
    education: Vec<Education>,
}

#[derive(Deserialize)]
struct Links {
    email: String,
    site: String,
    github: String,
    linkedin: String,
}

#[derive(Deserialize)]
struct SkillGroup {
    group: String,
    items: Vec<String>,
}

#[derive(Deserialize)]
struct Company {
    name: String,
    note: String,
    roles: Vec<Role>,
}

#[derive(Deserialize)]
struct Role {
    title: String,
    start: String,
    end: String,
    location: String,
    generic: bool,
    bullets: Vec<String>,
}

#[derive(Deserialize)]
struct Education {
    school: String,
    detail: String,
    year: String,
    generic: bool,
}

#[component]
pub fn ResumePage() -> impl IntoView {
    let resume: Resume = toml::from_str(MASTER).expect("resume/master.toml is valid");
    let header = header(&resume);
    let skills = resume.skills.iter().map(skill_group).collect_view();
    let experience = resume.companies.iter().map(company).collect_view();
    let education = resume
        .education
        .iter()
        .filter(|e| e.generic)
        .map(education)
        .collect_view();

    view! {
        <div class="text-base text-gray-900">
            {header}
            <Section title="Summary"><p>{resume.summary}</p></Section>
            <Section title="Skills">{skills}</Section>
            <Section title="Experience">{experience}</Section>
            <Section title="Education">{education}</Section>
        </div>
    }
}

fn header(resume: &Resume) -> impl IntoView + use<> {
    view! {
        <div class="text-center">
            <h1 class="text-4xl font-black">{resume.name.clone()}</h1>
            <div class="mt-1 text-gray-700">{resume.headline.clone()}</div>
            <div class="flex flex-wrap justify-center mt-1 text-sm gap-x-3 gap-y-2">
                <span>{resume.location.clone()}</span>
                <a class=LINK href=format!("mailto:{}", resume.links.email)>{resume.links.email.clone()}</a>
                <a class=LINK href=resume.links.site.clone()>"johnschoeman.com"</a>
                <a class=LINK href=resume.links.github.clone()>"github"</a>
                <a class=LINK href=resume.links.linkedin.clone()>"linkedin"</a>
                <a class=format!("{LINK} print:hidden") href="/resume.pdf">"pdf"</a>
            </div>
        </div>
    }
}

#[component]
fn Section(title: &'static str, children: Children) -> impl IntoView {
    view! {
        <section class="mt-8 print:mt-4">
            <h2 class="pb-1 mb-3 text-sm font-bold tracking-widest uppercase border-b border-gray-300">
                {title}
            </h2>
            {children()}
        </section>
    }
}

fn skill_group(group: &SkillGroup) -> impl IntoView + use<> {
    view! {
        <div>
            <span class="font-semibold">{format!("{}: ", group.group)}</span>
            {group.items.join(" • ")}
        </div>
    }
}

fn company(company: &Company) -> Option<impl IntoView + use<>> {
    let roles: Vec<_> = company.roles.iter().filter(|r| r.generic).collect();
    if roles.is_empty() {
        return None;
    }
    Some(view! {
        <div class="mt-6 print:mt-3">
            <h3 class="text-lg font-semibold">{company.name.clone()}</h3>
            <div class="text-sm italic text-gray-700">{company.note.clone()}</div>
            {roles.into_iter().map(role).collect_view()}
        </div>
    })
}

fn role(role: &Role) -> impl IntoView + use<> {
    let dates = if role.end.is_empty() || role.end == role.start {
        role.start.clone()
    } else {
        format!("{} – {}", role.start, role.end)
    };
    view! {
        <div class="mt-4 print:mt-2 break-inside-avoid">
            <div class="flex flex-wrap justify-between gap-x-4">
                <h4 class="font-semibold">{role.title.clone()}</h4>
                <div class="text-sm text-gray-700">
                    {format!("{dates} · {}", role.location)}
                </div>
            </div>
            <ul class="pl-6 mt-1 list-disc">
                {role.bullets.iter().map(|b| view! { <li class="mt-1">{b.clone()}</li> }).collect_view()}
            </ul>
        </div>
    }
}

fn education(education: &Education) -> impl IntoView + use<> {
    view! {
        <div class="flex flex-wrap justify-between gap-x-4">
            <div>
                <span class="font-semibold">{education.school.clone()}</span>
                {format!(" — {}", education.detail)}
            </div>
            <div class="text-sm text-gray-700">{education.year.clone()}</div>
        </div>
    }
}
