flowchart TD
  %% =========================
  %% STYLING DEFINITIONS
  %% =========================
  classDef page fill:#e1f5fe,stroke:#01579b,stroke-width:2px,color:#000
  classDef component fill:#fff9c4,stroke:#fbc02d,stroke-width:1px,color:#000
  classDef layout fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px,stroke-dasharray: 5 5,color:#000
  classDef api fill:#e8f5e9,stroke:#1b5e20,stroke-width:2px,color:#000
  classDef middleware fill:#f1f8e9,stroke:#33691e,stroke-width:1px,color:#000
  classDef db fill:#fff3e0,stroke:#e65100,stroke-width:2px,color:#000
  classDef external fill:#fce4ec,stroke:#880e4f,stroke-width:2px,color:#000

  %% ==========================================
  %% FRONTEND LAYER (Client Side)
  %% ==========================================
  subgraph Frontend["Frontend Layer (Client)"]
    direction TB

    %% --- Root Layout ---
    subgraph Root["Root Layout (App Router)"]
      RL["/src/app/layout.tsx<br/>RootLayout<br/>(SessionProvider, Fonts)"]:::layout
      
      subgraph GlobalUI["Global UI Components"]
        Header["Header<br/>(Menu, Auth CTAs)"]:::component
        Footer["FooterSection<br/>(Links, Privacy, TOS)"]:::component
      end
      RL --> Header
      RL --> Footer
    end

    %% --- Public Routes ---
    subgraph PublicRoutes["Public Routes"]
      direction TB
      
      subgraph RouteHome["/"]
        Home["Page: Home"]:::page
        Hero["HeroSection"]:::component
        CommitteesPublic["Committees"]:::component
        News["News"]:::component
        Home --> Hero & CommitteesPublic & News
      end

      subgraph RouteAbout["/about"]
        AboutPage["Page: About"]:::page
        AboutSection["AboutSection"]:::component
        StatsSection["StatsSection"]:::component
        TeamSection["TeamSection"]:::component
        AboutPage --> AboutSection & StatsSection & TeamSection
      end

      subgraph RouteThisYear["/this-year"]
        ThisYear["Page: This Year"]:::page
        CommitteesTY["Committees"]:::component
        Pricing["Pricing"]:::component
        Venues["Venues"]:::component
        Schedule["Schedule"]:::component
        ThisYear --> CommitteesTY & Pricing & Venues & Schedule
      end

      subgraph RouteFAQ["/faq"]
        FAQPage["Page: FAQ"]:::page
        FAQs["FAQs Component"]:::component
        FAQPage --> FAQs
      end

      subgraph RouteLegal["/legal/*"]
        Privacy["Page: Privacy"]:::page
        TOS["Page: TOS"]:::page
      end
    end

    %% --- User Routes ---
    subgraph UserRoutes["User Routes (/user/*)"]
      direction TB

      %% Auth Pages
      subgraph UserAuthPages["Auth Pages"]
        LoginPage["Page: Login"]:::page
        SignupPage["Page: Signup"]:::page
        LoginCmp["Comp: Login Form"]:::component
        SignupCmp["Comp: Signup Form"]:::component
        LoginPage --> LoginCmp
        SignupPage --> SignupCmp
      end

      %% App Shell & Dashboard
      subgraph UserAppShell["App Shell Area"]
        AppShell["Sidebar Layout Shell<br/>(SidebarProvider, Inset)"]:::layout
        AppSidebar["AppSidebar"]:::component
        AppShell --> AppSidebar

        subgraph DashRoutes["Protected Pages"]
          DashboardPage["Page: Dashboard"]:::page
          DashboardMain["Dashboard Logic<br/>(Info -> Type -> Apply -> Payment)"]:::component
          InfoWidget["Comp: Personal Information Fill Out Widget"]:::component
          TypeSelectWdiget["Comp: Application Type Select Widget"]:::component
          ApplyWidget["Comp: Application Fill Out Wdiget"]:::component

          ApplicationsPage["Page: Applications"]:::page
          ApplicationsList["Comp: App List"]:::component

          PaymentPage["Page: Payment"]:::page
          PaymentWidget["Comp: Payment Widget"]:::component

          subgraph AdminAuthPages["Admin Protected Pages"]
            AdminUsersPage["Page: Admin Users"]:::page
            UsersAdmin["Comp: Users Table"]:::component
            AdminAppsPage["Page: Admin Applications"]:::page
            AppsAdmin["Comp: Apps Table"]:::component
          end
        end

        %% Connection between Pages and Shell Layout
        DashboardPage -.->|Wrapped by| AppShell
        ApplicationsPage -.->|Wrapped by| AppShell
        PaymentPage -.->|Wrapped by| AppShell
        AdminUsersPage -.->|Wrapped by| AppShell
        AdminAppsPage -.->|Wrapped by| AppShell

        %% Component Connections
        DashboardPage --> DashboardMain
        DashboardMain --> InfoWidget
        InfoWidget --> TypeSelectWdiget
        TypeSelectWdiget --> ApplyWidget
        ApplyWidget --> PaymentWidget
        ApplicationsPage --> ApplicationsList
        PaymentPage --> PaymentWidget
        AdminUsersPage --> UsersAdmin
        AdminAppsPage --> AppsAdmin
      end
    end
  end

  %% ==========================================
  %% BACKEND LAYER (Server Side)
  %% ==========================================
  subgraph Backend["Backend Layer (Server)"]
    direction TB
    
    subgraph APILayer["API Routes (src/pages/api/*)"]
      direction TB
      
      subgraph Auth["Auth APIs"]
        NextAuth["/api/auth/[...nextauth]<br/>NextAuth (credentials/google)"]:::api
      end

      subgraph Middleware["Shared Middleware"]
        Preflight["preFlightChecks<br/>(req,res)"]:::middleware
        AuthAdmin["authAdmin<br/>(req,res)"]:::middleware
        TursoClient["getTursoClient<br/>(db connection)"]:::middleware
      end

      subgraph Retrieve["Retrieve APIs (/retrieve)"]
        GetCommittees["POST /getCommittees<br/>SELECT * FROM committees"]:::api
        GetAllApps["POST /getAllApplications<br/>Admin: JOIN all tables"]:::api
        GetPeopleInfo["POST /getPeopleInfo<br/>Admin: users -> people"]:::api
        GetAdmin["POST /getAdmin<br/>Check admin status"]:::api
        GetApplications["POST /getApplications<br/>Get a specific user's applications"]:::api
        GetDelegations["POST /getDelegations<br/>Get delegations"]:::api
        GetPayments["POST /getPayments<br/>Get a specific user's payments"]:::api
        GetUsers["POST /getUsers<br/>Get all user and their details"]:::api
      end

      subgraph Modify["Modify APIs (/modify)"]
        Signup["POST /signup<br/>Create user"]:::api
        UpdateUser["POST /updateUser<br/>Update a user's details"]:::api
        SetPeopleInfo["POST /setPeopleInfo<br/>Upsert people row"]:::api
        SetApplication["POST /setApplication<br/>Create application"]:::api
        AcceptApplication["POST /acceptApplication<br/>Set status"]:::api
        SetPayment["POST /setPayment<br/>Create payment req"]:::api
        AcceptPayment["POST /acceptPayment<br/>Mark completed"]:::api
      end
    end

    subgraph Database["Data Persistence"]
      DB["TursoDB (LibSQL)"]:::db
    end

    %% Internal Backend Wiring
    Modify & Retrieve --> Preflight
    GetAllApps & GetPeopleInfo & UpdateUser & SetPeopleInfo & SetApplication & AcceptApplication & SetPayment & AcceptPayment & GetUsers & GetApplications & GetPayments --> AuthAdmin

    Retrieve --> TursoClient
    Modify --> TursoClient
    AuthAdmin --> TursoClient
    TursoClient --> DB
  end

  %% =========================
  %% EXTERNAL SERVICES
  %% =========================
  MyMUN["MyMUN Public API<br/>https://mymun.com/api/..."]:::external

  %% =========================
  %% CROSS-LAYER CONNECTIONS
  %% =========================

  %% -- Data Fetching (Solid Lines) --
  CommitteesPublic & CommitteesTY -->|fetch POST| GetCommittees
  StatsSection -->|fetch GET| MyMUN
  
  LoginCmp -->|NextAuth signIn| NextAuth
  SignupCmp -->|fetch POST| Signup
  SignupCmp -.->|NextAuth signIn| NextAuth

  AppSidebar -->|fetch POST| GetAdmin
  
  InfoWidget -->|fetch POST| SetPeopleInfo
  ApplyWidget -->|fetch POST| SetApplication

  PaymentWidget -->|fetch POST| SetPayment
  PaymentWidget -->|fetch POST| GetPayments

  UsersAdmin -->|fetch POST| GetUsers
  UsersAdmin -->|fetch POST| UpdateUser

  AppsAdmin -->|fetch POST| GetAllApps
  AppsAdmin -->|fetch POST| AcceptApplication
  AppsAdmin -->|fetch POST| SetPayment
  AppsAdmin -->|fetch POST| AcceptPayment
  UsersAdmin -.->|fetch| GetPeopleInfo

  ApplicationsList -->|fetch POST| GetApplications
  ApplyWidget -->|fetch POST| GetDelegations

  %% -- Navigation (Dotted Lines) --
  Header -.->|Nav| AboutPage & ThisYear & FAQPage & LoginPage & SignupPage & DashboardPage
  Footer -.->|Nav| AboutPage & ThisYear & FAQPage & Privacy & TOS
  Hero -.->|CTA| SignupPage & LoginPage
  LoginCmp & SignupCmp -.->|Redirect| DashboardPage
  AppSidebar -.->|Nav| DashboardPage & ApplicationsPage & PaymentPage & AdminUsersPage & AdminAppsPage