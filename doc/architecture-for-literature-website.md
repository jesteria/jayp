# architecture for literature website   

## Backend   

Here where we refer to Supabase we might prefer a scale-to-zero cost-effective solution such as Neon   

[Why Neon? - Neon Docs](https://neon.com/docs/get-started/why-neon)    

[Pricing — Neon](https://neon.com/pricing)    

[Scale to Zero - Neon Docs](https://neon.com/docs/introduction/scale-to-zero)    

[Getting started with Neon Data API - Neon Docs](https://neon.com/docs/data-api/get-started)    

Tempting to use something like Supabase s.t. no or little need for separate backend (to maintain and keep running and/or spin up and down).   

**However**, this setup does not appear to have complete off-the-shelf solutions, which is a danger.   

*Conceivable* that it's in part a problem of unfamiliarity with the space. Perhaps what we want is something like an "**admin panel** for blogging to a custom api"….   

## Frontend   

Presuming something like the above, what remains are two client-side apps, (or one bifurcated app).   

### Admin   

The admin panel should be built as a Single Page App (or with Static Site Generation though this likely makes less sense or would be more complicated).   

It "merely" provides authenticated (JWT?) access to the Supabase API (GraphQL or REST or anyway Supabase.js) — administration of whatever tables/etc. the authenticated user can access.   

The most important aspect of this experience is likely the editor. (We *might* supply document conversion in the future, but the editor will be necessary, regardless, and might make document conversion unnecessary.)   

Preferably, the editor will permit accurate live preview of edited articles.   

Preferably, whatever libraries/frameworks are used will make this "Just Work."   

Upon "save" and "publish", the public website is regenerated. (This can and likely should be done via database hook, etc., rather than it concern the admin app.)   

(Ideally, articles would have attributes like `publish_date` which may be `null`, or whatever, and the hook would handle all the different cases whereby a save would and wouldn't trigger regeneration, and what would be generated.)   

### Web   

The public website should be SSG with hardly any client-side JavaScript.   

It shouldn't depend on the admin site at all; rather – during generation – only on the Supabase API.   

(However, the admin might depend on the public web site, to generate live previews.)   

**App**   

For sanity of caching, etc., each generated page file should almost certainly contain JavaScript by which it includes the non-article contents – the header, footer, margins, etc. This way the articles can truly be forever-cacheable. (But all files remain static, without a live backend.) The meta contents – and the indexes – must be cacheable no longer than necessary to reflect an update. And each article must have a similarly-updateable but cached static endpoint which redirects to the latest published version of the article. But even if your browser doesn't support JavaScript or otherwise things are out of date, any loaded article works.    

I.e. each generated article version looks like:   

```

html

    head

    /head



    body

        article

        /article

    /body

/html

```

Even on its own, the above should render a legible article. In reality this file might have a nav node above the article node, but which is empty until filled out by JavaScript insertion. As well, for future-proofing, it might have empty nodes for above, left, right and below the article.    

 --- 

Should ultimately be extended as a PWA, merely to permit **installation**, **offline use** and **notifications**.    

Could even work out **background sync** to automatically download new issues/articles (over Wi-Fi) as they come available. (And depending on implementation of search this might not be tough either. Easiest would be if the local search data corpus is small enough to just download in its entirety. But also could split into evenly-sized, chronologically-ordered chunks – so long as a historical article isn't modified, the chunk containing it doesn't change, and its file name doesn't change; if it does, then it does, and it's [re]loaded.)   

Notifications might be sent when a new blog post / article is published.   

Any library framework in use might help with this … or not in so far as it's generated to a static site. Regardless, these shouldn't be code-heavy to implement.    

The multipage app can even be given **navigational transitions** very easily with CSS.   

[Smooth transitions with the View Transition API  \|  View Transitions  \|  Chrome for Developers](https://developer.chrome.com/docs/web-platform/view-transitions)    

[View Transition API](https://developer.mozilla.org/en-US/docs/Web/API/View_Transition_API)    

[dom-examples/view-transitions/mpa/styles.css at main · mdn/dom-examples](https://github.com/mdn/dom-examples/blob/main/view-transitions/mpa/styles.css#L34)    

## Libraries   

**Core**   

There are more frontend libraries than one could possibly imagine.   

Maybe try SvelteKit – configured for SPA (for the serverless admin) and a single page/section configured for SSG. (And both can share a component that renders static site pages.)   

`Vue` might be a good place to start. `Nuxt` is a big `Vue` framework supplying features such as SSG. (Others such as ~~VitePress~~ offer even fancier SSG … though unclear what makes the most sense, or if it matters. Nuxt may offer all these features now. Also might consider ~~Astro.~~) That alone might answer a lot for the public website.   

The admin site is far less obvious. A Superbase.js library exists (and a nuxt plugin for this)…. (And public templates could be using this as well.) And, very complex and high-level CMS products exist, which do *more* than we need. (Maybe they're worthwhile. But it's unclear that that makes sense.)   

Anything we can get "for free," we'll take. But the trickiest thing is just the WYSIWYG editor. The rest might not be such a big deal….   

TipTap, Quil, etc. recommended for WYSIWYG.    

**Style**   

[GitHub - shadcn-ui/ui: Beautifully designed components that you can copy and paste into your apps. Accessible. Customizable. Open Source.](https://github.com/shadcn-ui/ui)    

[PrimeVue \| Vue UI Component Library](https://primevue.org/)    

## Data   

### Preview modes   

App should most likely include both admin and public in one. SSG prerenderer can apparently ignore the admin path.    

And this way the entire app can be bundled as an SPA for the admin site (presumably hosted at `admin.DOMAIN/`) – though in this case it would be good to disable routing of the public site or hide it somewhere (like under `/preview/`) and host the admin at root (or redirect to it).   

Worth seeing how worthwhile each of these options are relative to each other, in addition to and/or in lieu of each other.   

**In-editor**: could perhaps give the WYSIWYG editor the appropriate styles/stylesheet to make it look pretty close to the end-result and like editing in-page.   

**In-form**: still needn't be a database concern. Just a rendering of the table's associated template (partial) (component) in an admin tab or panel. (To the extent that this reads the database, we can just make it more testable/pluggable/configurable/composable … or perhaps even reach into our database/API interface that way … though simple is best….)   

Presumably straightforward to render a single layout/template in JS with given context and perhaps that's the best way to do previews. Maybe…   

[](https://stackoverflow.com/questions/58722608/how-do-i-render-a-child-component-within-an-iframe-in-vue)    

[](https://stackoverflow.com/questions/43799416/dynamically-mount-a-single-file-component-in-vue-js)    

**Live preview** beyond this perhaps unnecessary; though, it's a fairly data-complex site, so it might be nice. (Could perhaps offer a full-screen or full-window or modal expansion of the in-form preview, which renders full page.) (…Note however that with mezzanine site much of layout is data-based so an expanded preview perhaps a good idea, but only conceivable against a saved version. ~~Could perhaps render the requested page while in a transaction which sets the version to published, then rolls it back?~~) Having the full app could permit other things; though, it seems we can't keep a transaction open during a render/load. Rather, could use this to preview versions, in the actual site, (which might be nice). Either the app might be able to offer hooks to set versions to pseudo-published or perhaps could offer a function to populate a temp table to override published data only in the authenticated session.   

Say, functions `begin_session_overrides` and `end_session_overrides`, which create/drop a temporary table in which draft versions are set published. Whatever views are applicable could watch for such temps; or, (perhaps less safe but more straightforward), could create a temp table with the same name as the one that would otherwise be updated, populate it from that, and update it. (Search path should support override; or if need be it could be updated.) App would want to record this and set a banner (with a cancel button if applicable). The end function could drop the temp table – the authenticated user shouldn't have permission to drop any table (other than its own temp table), so that's good – and function could determine schema to which temp table was assigned to ensure the temp table is the one dropped.    

```

CREATE TEMP TABLE post

AS SELECT * FROM post;

```

```

" confirm it's a temp table

DECLARE tmp_schema text;



" maybe this query maybe not 😏

" might have to check that it belongs to auth user

" as other users could be doing same

SELECT table_schema INTO STRICT tmp_schema

FROM information_schema.columns 

WHERE table_name = 'post'

      AND table_schema LIKE 'pg_tmp_%';



"not needed with strict above

"IF NOT FOUND THEN

"    RAISE EXCEPTION …

"ENDIF;



"whatever

drop table tmp_schema . 'post'::regclass;

```

[Are temporary tables in postgresql visible over all client sessions?](https://stackoverflow.com/a/41179019)    

[Can a Temporary Table Have the Same Name as a Permanent Table in PostgreSQL?](https://www.commandprompt.com/education/can-a-temporary-table-have-the-same-name-as-a-permanent-table-in-postgresql/)    

In-site editing probably unnecessary.   

### Draft mode   

Probably a must have. (See below.)   

### Versioning   

Might support this….   

Could ultimately have a side panel which lists a page's versions and offers to edit (and publish) any one of them.    

Page form actions: save (version as) draft, publish (version), (revert), (delete draft), (retract/unpublish).   

**Page and/or Post table**   

|    entity\_id   <br> |                                                       bigint GENERATED BY DEFAULT AS IDENTITY (or serial)   <br> |                                                                  Pk (entity\_id, version\_id)   <br> |

|:---------------------|:-----------------------------------------------------------------------------------------------------------------|:-----------------------------------------------------------------------------------------------------|

|   version\_id   <br> |      (ideally a serial per entity but perhaps not reasonable in which case perhaps an identity or serial)   <br> |                      When adding version to existing entity, just specify existing entity\_id   <br> |

|     published   <br> |          bool (true or null)<br><br>(perhaps: `CONSTRAINT published_not_false CHECK(published != false)`)   <br> | No more than one per entity can be true<br><br>`EXCLUDE (entity_id WITH =) WHERE (published)`   <br> |

| publish\_date   <br> | TIMESTAMPTZ<br><br>(Perhaps also an index on `(published, publish_date)` for listing posts on site pages)   <br> |                                                             Set whenever version is published   <br> |

| retract\_date   <br> |                                                                                               TIMESTAMPTZ   <br> |                                                    Perhaps only set when explicitly retracted   <br> |

|  create\_date   <br> |                                                                    TIMESTAMPTZ DEFAULT CURRENT\_TIMESTAMP   <br> |                                                                Set automatically on insertion   <br> |

|  modify\_date   <br> |                                                                                                                  |                                                                        …on insertion & update   <br> |



ancestor\_id fk(self) if saved from another version then that version. revert deletes version and opens ancestor. Or perhaps this is just frontend and can only revert prior to saving.    

Triggers:   

modify\_date   

```

CREATE OR REPLACE FUNCTION update_modified_column()

RETURNS TRIGGER AS $$

BEGIN

NEW.updated_at = clock_timestamp();

RETURN NEW;

END;

$$ language 'plpgsql';



CREATE TRIGGER page__update_modified_time

BEFORE INSERT OR UPDATE ON page

FOR EACH ROW EXECUTE PROCEDURE update_modified_column();

```

Publish\_date   

```

create or replace function set_publish_date()

returns trigger as $$

begin

new.publish_date = clock_timestamp();

end; $$ language plpgsql;



CREATE TRIGGER page__set_publish_date

BEFORE INSERT OR UPDATE OF published ON page

FOR EACH ROW

WHEN (new.publish_date is null and new.published is true)

EXECUTE PROCEDURE set_publish_date();

```

Perhaps also a trigger to unset published on other versions when published set….   

Could also set retract\_date when published set to false (and fix to null) – (and thereby avoid setting this date above when simply unsetting published).    

**Example queries**   

Entity list:   

```

with latest_versions as (

  select distinct on (entity_id) *

  from [pages|posts]

  order by entity_id desc, create_date desc, version_id desc

)

select * from latest_versions

order by create_date desc

```

Presumably this is the only/best way to only get the most recent version of each entity. (But can experiment and/or EXPLAIN.)   

Also unclear whether could produce this via JS (or graphql), but could write the CTE portion as a view or function: `latest_versions(table)`.   

```

supabase

.rpc('latest_versions', {table: 'page'})

.order('create_date', {ascending: false})

```

Dedicated views would be cleaner though. And these have to be separate tables with object-specific fields; so may as well template them out and apply views rather than any function.   

```

supabase

.rpc('latest_versions', {table: 'page'})

.order('create_date', {ascending: false})

```

(AnyType lost above code? Anyway, meant to be simple select from `page__latest_versions`.)   

Get (versions) for editing:   

```

supabase

.from('pages')

.select()

.eq('entity_id', entity_id)

```

Form should populate data of latest version.    

Version panel should list all versions. Selecting alternate should populate in form (and update window location) but nothing else.   

Whenever there is a non-latest published version, a notice should be put at top of screen (perhaps linking to published version and/or version listing).    

Add new ("Save draft" or, if unsaved, "Publish version"):   

(neither entity\_id nor version\_id provided)   

```

if not exists (select from new.entity_table::regclass where entity_id = new.entity_id) then

  raise exception…

end if;

```

```

select entity_id, coalesce(page.nav_label, link.nav_label), …

from site_tree

full outer join page__latest as page using(entity_id)

full outer join link__latest as link using (entity_id)

```

### Page hierarchy   

Unlike posts, pages (and links?) have an ancestor hierarchy….   

(After considerable thought), perhaps best accomplished as a dedicated table, whose elements each specify the entity (and entity table) to which they link. (**OR** actually see below that for non-polymorphic version.)   

|    entity\_id   <br> | bigint not null   <br> |                                                                        pk(entity\_id, entity\_table)   <br> |

|:---------------------|:-----------------------|:------------------------------------------------------------------------------------------------------------|

| entity\_table   <br> | string not null   <br> |                                                                                                             |

|    parent\_id   <br> |          bigint   <br> | ref(self)<br><br>`FOREIGN KEY (parent_id, parent_table) REFERENCES [self] (entity_id, entity_table)`   <br> |

| parent\_table   <br> |          string   <br> |                                                                                                             |



Might enforce polymorphic reference via a trigger which conditionally does e.g.: `RAISE EXCEPTION 'Period between % and % is already taken', NEW.begins_at, NEW.finishes_at`   

```

select entity_id, url_path, coalesce(nav_label, title)

from site_tree

join page__latest using (entity_id)

union

select entity_id, url_path, coalesce(nav_label, title)

from site_tree

join link__latest using (entity_id)

union

select entity_id, url_path, coalesce(nav_label, title)

from site_tree

join blog_listing__latest using (entity_id)

```

Might even be able to just test that it's a valid table reference and then *cast* to table for the query check:   

```

if not exists (select from new.entity_table::regclass where entity_id = new.entity_id) then

  raise exception…

end if;

```

 --- 

**OR**, perhaps nix the polymorphism, (for easier querying, etc.). Integrity might still need be enforced but not so complexly (who cares if an entry is added to the tree without a published version? – rather only ensure referenced by no more than one content table).   

Versioning tables kept as is, but perhaps named like `page_content`, `link_content`, `blog_content`.   

Hierarchy table instituted as `site_tree`. Page and link content tables' `entity_id`s reference the `site_tree.entity_id` (rather than own identity sequence). (Plus they may add optional value column for `nav_label`.)   

`site_tree` needs only two columns: `entity_id` and `parent_id`.   

Query as simple as (besides the CTE for the hierarchy):   

```

select entity_id, coalesce(page.nav_label, link.nav_label), …

from site_tree

full outer join page__latest as page using(entity_id)

full outer join link__latest as link using (entity_id)

```

(or join with a published view like `page__published` for live site).   

Or could use union (to simplify the select portion):   

```

select entity_id, url_path, coalesce(nav_label, title)

from site_tree

join page__latest using (entity_id)

union

select entity_id, url_path, coalesce(nav_label, title)

from site_tree

join link__latest using (entity_id)

union

select entity_id, url_path, coalesce(nav_label, title)

from site_tree

join blog_listing__latest using (entity_id)

```

(or perhaps title should be what's in nav and page should have content title or "heading", as in legacy app).   

Could perhaps even keep a lookup table / sequence of `tree_content[.table_name]` with elements like "page", such that above could be generated in a loop by a view?   

Could also use generated column(s) to give the two tables a consistent interface for either query scheme above (and/or for iterating over a lookup table).   

[5.4. Generated Columns](https://www.postgresql.org/docs/current/ddl-generated-columns.html)    

 --- 

**OR**, even better, perhaps use built-in table inheritance, which appears made for above.   

`nav`:   

| entity\_id   <br> |                                 bigint generated by default as identity   <br> |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   pk   <br> |

|:------------------|:-------------------------------------------------------------------------------|:------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|

| parent\_id   <br> |                                                                  bigint   <br> |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       ref(self)<br>` REFERENCES nav`   <br> |

|   url\_ref   <br> |                                                                    text   <br> |   full location (starts with protocol or forward slash) for links OR type-specific slug for pages and blog posts (may contain internal slashes) (full path route determined by frontend – for pages by default `'/' + url_ref` and for blog posts `'/blog/' + url_ref` with appropriate input cleanup on frontend)<br><br>(Of course blog posts should not generally be in this table at all and `post` table will NOT inherit this one; however can offer a `post_link` table which does, if we ever wanted to include such a link in the nav.)<br><br>This column should be indexed for lookups. It should not generally be unique; though in page-type tables it should also be unique. <br><br>`CREATE INDEX nav_url_ref_index ON nav (url_ref)`   <br> |

|      label   <br> |                                                                    text   <br> |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        Basically the usual title by default; when these should differ, user can fill out something like `content_title` in the child table, (but otherwise this label is used as the title and referred to as such).   <br> |

|  published   <br> | Steal from versions definition (multiple inheritance will not be upset)   <br> |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    Absolutely necessary for this to play nice with versioning, and quite reasonable to add. (If something really doesn't want this functionality it can just always set it to true.)   <br> |



Items should only ever be inserted into a child table – except perhaps for links which can perhaps live above. When querying above to build the nav, child table items included by default – along with `tableoid` (optionally), such that frontend can know how to reverse (build) the nav hrefs from `url_ref` (by casting `oid` to name).   

Otherwise, `page` table inherits `nav` (and perhaps it is the only table which does).    

Should perhaps do inheritance with versioning schema outlined above as well. (Can even use this to list all recent drafts in the admin.) `page` table inherits both `nav` and `version`.   

Base tables: nav, version   

page inherits (nav, version)   

post inherits (version) (also features url\_ref or slug on its own tho – so perhaps even both bases inherit a common base for this?)   

post\_link inherits (nav) (basically just a link with own table to differentiate routing)   

post\_list inherits (nav, version) OR simply (page) (and like a post has a M2M with post\_category to restrict what it lists)   

Note that the sequence of entity\_id will be inherited and so shared, and so undesired duplication should not occur. However, to prevent this entirely, might add a trigger to all tables, (even a "constraint" trigger), which ensures that when an entity\_id is specified by either an insert or an update, it isn't already in use by any *other* tables. (Within the one table uniqueness should be protected by its checks.) (Could simply query the base table to see which if any child tables are already using it.)   

(Alternatively could just specify entity\_id as uuid column no? Not a constraint but pretty good.)   

### Presentational elements   

Might make sense to create a separate set of tables representing complex page elements beyond text (…if this not already considered elsewhere).   

For example, could have tables like `slideshow` and `gallery`, which are many-to-one with page, and have an order (perhaps even similar to nav ordering above). These would have columns like: `page_id` and `page_order`, with a unique index composed of those two columns. And tables like `gallery_image`, many-to-one with gallery, much the same with columns gallery\_id and gallery\_order, as well as a column indicating the image itself. (This could be just an image path/URL or perhaps a foreign key to a common image table.)   

Even text blocks *could* be managed in this manner (rather than presuming a single central text panel for every page).   

(Or of course all of this could be left up to a WYSIWYG…. However, at least in the old mezzanine site, this was limited to certain functions and to filling in only one section of a page.)   

This might also be applied to the handling of the **title**, which didn't necessarily lie within the main content, and also was by default needed programmatically. This could be a default-applied element, along with the main content. Internally this could even respect variables like `$title`, which fills in the page's configured title, (until this element is changed, at which point you've solved the program of title vs. "content title").   

These components might be identified as `title` and `body`. (Really the latter should be simply "text" or "content" or "section" or "rich text" or "markup"…. But we might identify a "body" as the primary or sole rich text section and which is given special treatment.) Both types might support WYSIWYG; (though in this case `title` could support only inline tags such as `em` and `strong` and applying these would copy the literal title to this component in lieu of the variable as with any such edit). In the admin editor, a new page might be given a title component and an empty body component by default (saved when page is saved); these of course could be removed before saving.    

Even the **blog post listing** should perhaps be a component, giving full control over the layout of such pages, rather than having a separate special table/page for such pages – and which lacks the same customizability.   

A page's presentational **configuration** *might* also be split out from the page table itself (though this might not be necessary). For example, such as columns as the enumeration: `side_panel(left, right, bottom, none)`.   

Note that this is complicated by **versioning**, tho perhaps necessarily so. When a page is saved, of course it's a *version* which is *added* – and the same for all of its components (or at least all of which were "altered").    

Publishing information might be limited to pages, posts, etc. – components, tho versioned one way or another, get their publishing state from the page or post to which they're linked.    

Might allow both pages and posts to have components via dedicated thru tables:   

- `page` ← `component_body_page` → `component_body`   

- `post` ← `component_body_post` → `component_body`   

   

(There should simply be no ~~`component_bloglisting_post`~~ and perhaps there's no need for any thru table.)   

(Thanks to this design, it *might* even make sense to reuse components across pages, in so far as the content is identical – *e.g*. if a title is simply `$title`….)   

### Permanence   

Especially for the sake of simplicity in caching, and to reflect the above respect for versioning: **once a version is published, it should never be deleted **(nor its contents merely updated in place); rather, its file can be replaced with, say, an HTML redirect to the replacing version (or the most up-to-date version).    

This way we respect how REST is supposed to work, basically, and for that matter make caching far easier: once an item's *published* version is replaced with a newer published version, the old resource is retained – but replaced with an HTML redirect – and site references are updated to link to the new version. …   

### Redirects   

Note that versioned changes to `url_ref` will be tracked, so not as vital as initially considered. Nonetheless a useful feature.    

Can use base version table's history for the bulk of these perhaps via a view, e.g.…   

```

select

  entity_id,

  any_value(url_ref) filter (where published) as live_url,

  array_agg(url_ref) filter (where not published) as old_urls



from version



-- never-published drafts don't count

where publish_date is not null



group by entity_id



having



  -- must have a currently-live version to redirect to

  bool_or(published)



  -- and changed url targets

  and count(distinct url_ref) > 1

```

[4.2. Value Expressions](https://www.postgresql.org/docs/current/sql-expressions.html#SYNTAX-AGGREGATES)    

If necessary could perhaps use below (but `any_value` might do the trick):   

[First/last (aggregate) - PostgreSQL wiki](https://wiki.postgresql.org/wiki/First/last_(aggregate))    

Beyond that of course could record general redirects in a table….   

…Can also offer a separate table, `redirect`, to store redirects, ~~which are automatically (or by default) created whenever a page or post's slug is changed. (In this case however table will probably need a type column to indicate the content type being redirected, as these may be routed differently.)~~   

(And note however that nitro will probably need these to be inserted into build somehow and perhaps implemented as HTML equiv redirect pages.)   

### Routing   

Can handle pages with a default or final catch-all which queries database for the path.   

Only a few (one?) other case, the blog. IIRC mezzanine offers no special handling for links to blog on site; or anyway we don't use it – besides the blog panel, you can place links. Could perhaps offer a special case of the link, which is the blog listing page, and really just a link, but with special support to link to the blog (even a particular category, etc.); but, this needn't be at the database level, rather only in the app. As for routing, would work similarly, but looking up by slug subpath.   

Template to use would be clear-cut with this arrangement as well.    

→ Even bear in mind the standard for this might not be to use a router at all but simply to arrange the above with the naming of the templates.    

And sounds like nitro (nuxt, etc.) prerender by crawling links, so should work fine.    

[How to make Nuxt 3 correctly build SSG pages + dynamic API routes?](https://stackoverflow.com/questions/77292506/how-to-make-nuxt-3-correctly-build-ssg-pages-dynamic-api-routes)    

### Migration   

Even in initial local development, might make sense to dump current database … and load it into the target (supabase) (local) db under a dedicated schema, say `legacy`. Could then use this as source/seed for initial migration (and easy experimentation).   

[GitHub - dimitri/pgloader: Migrate to PostgreSQL in a single command!](https://github.com/dimitri/pgloader)    

Can then build new schema, say `app`, or `campaign` or `content`, with dedicated sql migration files, which build its tables, and map legacy data to new data.    

(Could even make all of this part of migration history, tho likely don't want old database backup itself to be part of this. Could split between schema-only and data-only dumps. Note also that once deployed you'll have no need of legacy schema and data, and rather will be fine with supabase's seed.sql file.)   

Supabase migration system seems fine, at least to start, (and using sql files, which makes sense).    

[Local development with schema migrations \| Supabase Docs](https://supabase.com/docs/guides/local-development/overview)    

```

-- base table for nav, version, etc.

create table content.content (

  -- primary key unique constraint shouldn't be inherited,

  -- but identity sequence should be;

  -- will require constraint trigger on all (sub)-tables that queries this table*

  -- to check that doesnt exist (in any other table)

  entity_id bigint not null generated by default as identity,



  -- note that ONLY published here not set automatically

  -- also appears that ALL descendents will require this

  published bool check (published is not false),



  published_at timestamptz,  -- can be set by trigger iff null and published set



  created_at timestamptz not null default now(),

  modified_at timestamptz not null default now(), -- requires trigger for each table to populate

);



create table content.version (

  …

) inherits (content.content);



-- better name than nav

create table content.tree (

  …

) inherits (content.content);



create table content.page (

  …

) inherits (content.tree, content.version);



create table content.post (

  …

) inherits (content.version);



create table content.post_listing (

  …

) inherits (content.page); -- might instead just use a page component!



create table content.post_category (

  …

)



create table content.post_category_post (

  …

) -- M2M



create table content.post_category_post_listing (

  …

) -- M2M



…

```

[prevent insert into parent table](prevent-insert-into-abstract-base-table.md)    

[prevent delicate key in table inheritance tree](prevent-delicate-key-in-table-inheritance-tree.md)    

**Ordering**   

Perhaps:   

```

group_rank smallint not null default nextval('this_sequence')

```

And rather than muck around beyond that can offer a function to the view to call to reorder, say:   

```

CREATE OR REPLACE FUNCTION tree_set_position(

  item_id tree.item_id%TYPE,

  group_rank tree.group_rank%TYPE,

) RETURNS TABLE (

  item_id tree.item_id%TYPE,

  group_rank tree.group_rank%TYPE,

) LANGUAGE plpgsql AS $$

BEGIN

  WITH branch AS (

    SELECT

      t1.item_id,

      t1.group_rank,

      ROW_NUMBER() OVER (

        ORDER BY t1.group_rank

      ) AS row_rank,

    FROM tree AS t1, tree AS branch

    WHERE branch.item_id = tree_set_position.item_id

      AND t1.parent_id = branch.parent_id

  ),

  item AS (

    SELECT row_rank

    FROM branch

    WHERE item_id = tree_set_position.item_id

  ),

  group AS (

    SELECT branch.*

    FROM branch, item

    WHERE branch.row_rank BETWEEN SYMMETRIC item.row_rank AND tree_set_position.group_rank

  ),

  head AS (

    SELECT

      MIN(group_rank) AS group_rank,

      MIN(row_rank) AS row_rank

    FROM group

  )

  UPDATE tree

  SET tree.group_rank = head.group_rank - head.row_rank + CASE

    WHEN group.item_id = tree_set_position.item_id

      THEN tree_set_position.group_rank

    WHEN group.row_rank > tree_set_position.group_rank

      THEN group.row_rank + 1

      ELSE group.row_rank - 1

    END

  FROM group, head

  WHERE tree.item_id = group.item_id

  RETURNING …

END;

$$;

```

## Publishing / building workflow   

- Kicked off by statement or transaction -triggered (rather than row-triggered) function for relevant tables   

- Can even use *transition tables* to query whether changes are themselves relevant (via `REFERENCING` clause of triggers)   

- Might insert row into dedicated table (either a deploy or build table or another) – for auditing (tho perhaps fuller auditing preferable) and perhaps for build management (see below). In this case perhaps another trigger on this table actually kicks off build.   

- Supabase offers a lot that we'll need (perhaps about everything) but apparently not a build environment. (Edge functions, sure, but these don't appear appropriate for builds.) Instead we can use a cloud provider or just GitHub Action with a webhook. (We'll want some sort of auth tho.)   

- Should have some control of overlapping builds. GitHub might help here. Regardless can query deploy table as to whether to upload artifacts or cancel in favor of another build, etc.    

- Can of course use same when updating app itself. Versioning can be app version + content build version.    

- Supabase does appear to offer storage and CDN so can upload build artifacts there   

- Such builds should also likely trigger database backup job and backup rotation. (See what supabase offers for backups anyway, tho likely want this anyway.) Apparently can of course just do a `pg_dump`.   

   

## Open source   

Might make sense with a basis in an open-source framework, perhaps with a name like `super-press` (tho I wouldn't be surprised if such a project name is already in use). Perhaps rather something like `pgrest-press`.   

