-- The continent of every country, after the UN geoscheme (M49):
-- https://unstats.un.org/unsd/methodology/m49/
--   * Countries on two continents: Russia is in Europe. Turkey, Cyprus, Georgia,
--     Armenia, Azerbaijan and Kazakhstan are in Asia. Egypt is in Africa.
--   * The Americas are split: Central America and the Caribbean are in North America.
--   * M49 also places remote islands: Bouvet Island and South Georgia in South
--     America, the French Southern Territories in Africa, Heard Island in Oceania.
--   * Not in M49: Kosovo (Europe) and Taiwan (Asia).
BEGIN;

ALTER TABLE public.countries_data ADD COLUMN continent text;

UPDATE public.countries_data AS country
SET continent = list.continent
FROM (VALUES
    ('africa', '
        AGO ATF BDI BEN BFA BWA CAF CIV CMR COD COG COM CPV DJI DZA EGY ERI ESH ETH GAB
        GHA GIN GMB GNB GNQ IOT KEN LBR LBY LSO MAR MDG MLI MOZ MRT MUS MWI MYT NAM NER
        NGA REU RWA SDN SEN SHN SLE SOM SSD STP SWZ SYC TCD TGO TUN TZA UGA ZAF ZMB ZWE
    '),
    ('antarctica', '
        ATA
    '),
    ('asia', '
        AFG ARE ARM AZE BGD BHR BRN BTN CHN CYP GEO HKG IDN IND IRN IRQ ISR JOR JPN KAZ
        KGZ KHM KOR KWT LAO LBN LKA MAC MDV MMR MNG MYS NPL OMN PAK PHL PRK PSE QAT SAU
        SGP SYR THA TJK TKM TLS TUR TWN UZB VNM YEM
    '),
    ('europe', '
        ALA ALB AND AUT BEL BGR BIH BLR CHE CZE DEU DNK ESP EST FIN FRA FRO GBR GGY GIB
        GRC HRV HUN IMN IRL ISL ITA JEY LIE LTU LUX LVA MCO MDA MKD MLT MNE NLD NOR POL
        PRT ROU RUS SJM SMR SRB SVK SVN SWE UKR UNK VAT
    '),
    ('north_america', '
        ABW AIA ATG BES BHS BLM BLZ BMU BRB CAN CRI CUB CUW CYM DMA DOM GLP GRD GRL GTM
        HND HTI JAM KNA LCA MAF MEX MSR MTQ NIC PAN PRI SLV SPM SXM TCA TTO USA VCT VGB
        VIR
    '),
    ('oceania', '
        ASM AUS CCK COK CXR FJI FSM GUM HMD KIR MHL MNP NCL NFK NIU NRU NZL PCN PLW PNG
        PYF SLB TKL TON TUV UMI VUT WLF WSM
    '),
    ('south_america', '
        ARG BOL BRA BVT CHL COL ECU FLK GUF GUY PER PRY SGS SUR URY VEN
    ')
) AS list (continent, codes)
WHERE country.cca3 = ANY (regexp_split_to_array(list.codes, '\s+'));

ALTER TABLE public.countries_data
    ALTER COLUMN continent SET NOT NULL,
    ADD CONSTRAINT countries_data_continent_valid CHECK (continent IN (
        'africa', 'antarctica', 'asia', 'europe', 'north_america', 'oceania', 'south_america'));
COMMENT ON COLUMN public.countries_data.continent IS 'UN geoscheme (M49), with the Americas split in two';

COMMIT;
