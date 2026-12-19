-- Wikimedia refuses the old link, and the site only loads images from flagcdn.com.
UPDATE public.countries_data SET "flagLink" = 'https://flagcdn.com/w320/af.png' WHERE cca3 = 'AFG';
