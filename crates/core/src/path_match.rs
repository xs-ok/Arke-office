// Copyright (C) 2026 Koimsurai
// SPDX-License-Identifier: AGPL-3.0-only
// Additional terms under section 7 of the license: see NOTICE.

//! Path queries: `/` and `\` are the same separator. Every part before the last matches one
//! directory ancestor in order (skipping folders is allowed), and the last part matches the
//! item's own name, folder or file. Paths are compared by their components, so a directory
//! keyword cannot match across two folder names.

use nucleo::Matcher;
use nucleo::pattern::{CaseMatching, Normalization, Pattern};

use crate::index_query::{NameMatch, exact_text, fuzzy_text};

/// A query split for matching. `dirs` holds the non-empty parts before `name`; `name` is the
/// last part and matches the item itself. Repeated and trailing separators are ignored.
pub(crate) struct TextPath<'a> {
    pub(crate) dirs: Vec<&'a str>,
    pub(crate) name: &'a str,
    pub(crate) had_separator: bool,
}

pub(crate) fn split(text: &str) -> TextPath<'_> {
    let text = text.trim();
    if !text.contains(['\\', '/']) {
        return TextPath {
            dirs: Vec::new(),
            name: text,
            had_separator: false,
        };
    }
    let mut parts: Vec<&str> = text
        .split(['\\', '/'])
        .map(str::trim)
        .filter(|part| !part.is_empty())
        .collect();
    let name = parts.pop().unwrap_or_default();
    TextPath {
        dirs: parts,
        name,
        had_separator: true,
    }
}

/// Pattern text for one part of a path query, using the same exact/similar rules as a name.
pub(crate) fn part_text(part: &str, names: NameMatch) -> String {
    match names {
        NameMatch::Exact => exact_text(part),
        NameMatch::Any | NameMatch::Similar => fuzzy_text(part),
    }
}

fn part_pattern(part: &str, names: NameMatch) -> Pattern {
    Pattern::parse(
        &part_text(part, names),
        CaseMatching::Ignore,
        Normalization::Smart,
    )
}

/// The directory parts of a path query, each matched against one ancestor folder name.
pub(crate) struct DirMatcher {
    parts: Vec<Pattern>,
}

impl DirMatcher {
    pub(crate) fn new(parts: &[&str], names: NameMatch) -> Self {
        Self {
            parts: parts.iter().map(|part| part_pattern(part, names)).collect(),
        }
    }

    pub(crate) fn is_empty(&self) -> bool {
        self.parts.is_empty()
    }

    /// Whether `path`'s ancestor folders have the parts in order. A part matches a whole folder
    /// name, itself or its pinyin; later parts continue below the folder matched by the previous
    /// one, and folders between them may be skipped.
    pub(crate) fn matches_path(
        &self,
        path: &str,
        matcher: &mut Matcher,
        buf: &mut Vec<char>,
    ) -> bool {
        let mut components = path
            .split(['\\', '/'])
            .filter(|component| !component.is_empty());
        for part in &self.parts {
            let Some(_matched) = components.by_ref().find(|component| {
                crate::pinyin::name_score(part, component, matcher, buf).is_some()
            }) else {
                return false;
            };
        }
        true
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn separators_are_equivalent_and_empty_parts_are_ignored() {
        let slash = split("客户/奥盟/知识");
        let backslash = split(r"客户\奥盟\知识");
        assert_eq!(slash.dirs, ["客户", "奥盟"]);
        assert_eq!(backslash.dirs, ["客户", "奥盟"]);
        assert_eq!(slash.name, "知识");
        assert_eq!(backslash.name, "知识");

        let trailing = split(r"客户//奥盟/");
        assert_eq!(trailing.dirs, ["客户"]);
        assert_eq!(trailing.name, "奥盟");
        assert!(trailing.had_separator);

        let plain = split("知识");
        assert!(plain.dirs.is_empty());
        assert_eq!(plain.name, "知识");
        assert!(!plain.had_separator);
    }
}
