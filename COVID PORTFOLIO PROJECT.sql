


--SELECT DATA THAT WE ARE GOING TO USE

-- Looking at Total cases vs Total Deaths
-- Shows likehood of dying if you contract cob=vid of user country
SELECT Location,date,total_cases,new_cases,total_deaths,population
	,(CAST(total_deaths AS float)/CAST(total_cases AS float))*100 as DeathPercentage
FROM portfolioproject..CovidDeaths
WHERE Location LIKE '%india%'
ORDER BY 1,2

-- Looking at Total cases and population
-- Shows What percentage of population got covid  
SELECT Location,date,total_cases,new_cases,population
	,(CAST(total_cases AS float)/CAST(population AS float))*100 as deathpercentage
FROM portfolioproject..CovidDeaths
WHERE Location LIKE '%india%'
ORDER BY 1,2

-- Looking at the countries with Highest Infection rate compared to  Population
SELECT
	location,
	date,
	total_cases ,
	population ,
	(CAST(total_cases AS FLOAT) / CAST(population AS FLOAT)) *100 AS infectionpercentage
FROM portfolioproject..CovidDeaths
ORDER BY infectionpercentage DESC


SELECT
	location,
	population,
	MAX(total_cases),
	MAX((CAST(total_cases AS FLOAT) / CAST(population AS FLOAT))) *100 AS infectionpercentage
FROM portfolioproject..CovidDeaths
GROUP BY location,population
ORDER BY infectionpercentage DESC

-- Show Countries with Highest Death Count per Population
SELECT  
	location,
	MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
FROM portfolioproject..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location	
Order by TotalDeathCount desc

-- Let's BREAK THINGS NOW CONTINENT
SELECT continent , 
	MAX(total_deaths) AS TotalDeathCount
FROM portfolioproject..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent 
ORDER BY TotalDeathCount DESC

-- Showing Continents with the highest death count per population
SELECT 
	continent,
	MAX(total_deaths) AS TotalDeathCount
FROM portfolioproject..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC

-- GLOBAL NUMBERS
SELECT date ,
		SUM(new_deaths) AS newdeaths,
		SUM(new_cases) AS newcases,
		SUM(new_deaths)/SUM(total_cases)*100 as deathpercentage
FROM portfolioproject..CovidDeaths
GROUP BY date

SELECT 
	SUM(CAST(new_deaths AS int)) AS newdeaths,
	SUM(CAST(new_cases AS int)) AS newcases,
	SUM(CAST(new_deaths AS float))/SUM(CAST(new_cases AS FLOAT) )*100 as deathpercentage
FROM portfolioproject..CovidDeaths
where continent IS NOT NULL


--LOOKING AT TOTAL POPULATION VS VACCINATION
--JOIN BOTH TABLE
WITH popvsvacc (continent,location,date,population,new_vaccinations,rollingpeoplevaccinated) AS (
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location) AS rollingpeoplevaccinated
FROM portfolioproject..CovidDeaths dea
JOIN portfolioproject..CovidVaccinations vac
ON dea.location = vac.location
AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
) SELECT * , (rollingpeoplevaccinated/population)*100 FROM popvsvacc


--temp table

CREATE TABLE #percentpopulationvaccinated(
	continent nvarchar(255),
	location nvarchar(255),
	date datetime,
	population numeric,
	new_vaccination numeric,
	rollingpeoplevaccinated numeric
)

INSERT INTO #percentpopulationvaccinated
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location) AS rollingpeoplevaccinated
FROM portfolioproject..CovidDeaths dea
JOIN portfolioproject..CovidVaccinations vac
ON dea.location = vac.location
AND dea.date = vac.date
SELECT * , (rollingpeoplevaccinated/population)*100 FROM #percentpopulationvaccinated


-- CREATE VIEW TO STORE DATA FOR VISUALIZATION
DROP view if exists percentpopulationvaccinated 

CREATE VIEW percentpopulationvaccinated AS 
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(vac.new_vaccinations) OVER (PARTITION BY dea.location ORDER BY dea.location) AS rollingpeoplevaccinated
FROM portfolioproject..CovidDeaths dea
JOIN portfolioproject..CovidVaccinations vac
ON dea.location = vac.location
AND dea.date = vac.date

