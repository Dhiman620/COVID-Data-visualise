Select * 
From newPrject..CovidDeaths
Where continent is not null
Order by 3,4

--Select * 
--From newPrject..CovidVaccinations
--Order by 3,4

--Select Data that we are going to be using
Select Location, date, total_cases, new_cases, total_deaths, population
From newPrject..CovidDeaths
Order by 1,2

--Looking at Total Cases vs Total Deaths
--shows likelihood of dying if you contract covid in youre country
Select Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From newPrject..CovidDeaths
Where location like '%states%'
and continent is not null
Order by 1,2


--Looking at Total Cases vs Population
--shows what percentage of populatin got covid

Select Location, date, Population, total_cases, (total_cases/population)*100 as CasePercentage
From newPrject..CovidDeaths
--Where location like '%India%'
Where continent is not null
Order by 1,2

--Looking at Countries with Highest Infecton Reat compared to Population
--3
Select Location, Population, Max(total_cases) as HighestInfectionCunt, (Max(total_cases/population))*100 as PercentagePopulationInfected
From newPrject..CovidDeaths
--Where location like '%India%'
--Where continent is not null
Group by Location, Population
Order by PercentagePopulationInfected desc

--4
Select Location, Population, date, Max(total_cases) as HighestInfectionCunt, (Max(total_cases/population))*100 as PercentagePopulationInfected
From newPrject..CovidDeaths
--Where location like '%India%'
--Where continent is not null
Group by Location, Population, date
Order by PercentagePopulationInfected desc

--Showing Countries with Highest Death Count per Popuiation
Select Location, Max(cast(Total_deaths as int)) as TotalDeathCount
From newPrject..CovidDeaths
--Where location like '%India%'
Where continent is not null
Group by Location
Order by TotalDeathCount desc


--LEt's BREAK THINGS DOWN BY CONTINENT

Select continent, Max(cast(Total_deaths as int)) as TotalDeathCount
From newPrject..CovidDeaths
--Where location like '%India%'
Where continent is not null
Group by continent
Order by TotalDeathCount desc

--Showing continents with the highest death count per population
Select continent, Max(cast(Total_deaths as int)) as TotalDeathCount
From newPrject..CovidDeaths
--Where location like '%India%'
Where continent is not null
Group by continent
Order by TotalDeathCount desc

-- GLOBAL NUMBER
--1
Select SUM(new_cases) as total_cases, Sum(cast(new_deaths as int)) as total_deaths,Sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
From newPrject..CovidDeaths
--Where location like '%states%'
Where continent is not null
--group by date
Order by 1,2

--2
Select location, Sum(cast(new_deaths as int)) as TotalDeathCount
From newPrject..CovidDeaths
--Where location like '%states%'
Where continent is null
and location not in('World', 'Europen Union', 'International')
group by location
Order by TotalDeathCount desc



--Looking at Total Population vs Vaccinations

Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
, Sum(Convert(int,vac.new_vaccinations)) OVER (Partition by dea.Location order by dea.location,
	dea.Date) as RollingPepoleVaccinated
--,(RollingPepoleVaccinated/population)*100
From newPrject..CovidDeaths dea
Join newPrject..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
Order By 2,3


--USE CTE
with PopvsVac ( Continent, Location, Date, population, new_vaccinations, RollingPepoleVaccinated)
as(
Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
, Sum(Convert(int,vac.new_vaccinations)) OVER (Partition by dea.Location order by dea.location,
	dea.Date) as RollingPepoleVaccinated
--,(RollingPepoleVaccinated/population)*100
From newPrject..CovidDeaths dea
Join newPrject..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--Order By 2,3
)
SELECT *, (RollingPepoleVaccinated/population)*100
From PopvsVac


-- TEMP TABLE
DROP Table if exists #percentPopulationVaccinated
Create Table #percentPopulationVaccinated
(
continent nvarchar(255),
Location nvarchar(255),
Date Datetime,
population numeric,
New_vaccinations numeric,
RollingPepoleVaccinated numeric)

Insert into #percentPopulationVaccinated
Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
, Sum(Convert(int,vac.new_vaccinations)) OVER (Partition by dea.Location order by dea.location,
	dea.Date) as RollingPepoleVaccinated
--,(RollingPepoleVaccinated/population)*100
From newPrject..CovidDeaths dea
Join newPrject..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--Order By 2,3

SELECT *, (RollingPepoleVaccinated/population)*100
From #percentPopulationVaccinated

-- Creating view
Create view PercentPopulationVaccinated as
Select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
, Sum(Convert(int,vac.new_vaccinations)) OVER (Partition by dea.Location order by dea.location,
	dea.Date) as RollingPepoleVaccinated
--,(RollingPepoleVaccinated/population)*100
From newPrject..CovidDeaths dea
Join newPrject..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--Order By 2,3

Select *
From PercentPopulationVaccinated







