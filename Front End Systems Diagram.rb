flowchart TD
  %% =========================
  %% STYLING DEFINITIONS
  %% =========================
  classDef page fill:#e1f5fe,stroke:#01579b,stroke-width:2px,color:#000;
  classDef component fill:#fff9c4,stroke:#fbc02d,stroke-width:1px,color:#000;
  classDef layout fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px,stroke-dasharray: 5 5,color:#000;

  %% =========================
  %% GLOBAL / PUBLIC SHELL
  %% =========================
  subgraph Root["Root Layout (App Router)"]
    direction TB
    RL["/src/app/layout.tsx<br/>RootLayout<br/>(SessionProvider, Fonts)"]:::layout
    
    subgraph GlobalUI["Global UI Components"]
      Header["Header<br/>(Menu, Auth CTAs)"]:::component
      Footer["FooterSection<br/>(Links, Privacy, TOS)"]:::component
    

      RL --> Header
      RL --> Footer


  %% =========================
  %% PUBLIC ROUTES
  %% =========================
  subgraph PublicRoutes["Public Routes (non-/user)"]
    direction TB
    
    subgraph RouteHome["/"]
      Home["Page: Home"]:::page
      Hero["HeroSection"]:::component
      CommitteesPublic["Committees"]:::component
      News["News"]:::component
      Home --> Hero
      Home --> CommitteesPublic
      Home --> News
    end

    subgraph RouteAbout["/about"]
      AboutPage["Page: About"]:::page
      AboutSection["AboutSection"]:::component
      StatsSection["StatsSection"]:::component
      TeamSection["TeamSection"]:::component
      AboutPage --> AboutSection
      AboutPage --> StatsSection
      AboutPage --> TeamSection
    end

    subgraph RouteThisYear["/this-year"]
      ThisYear["Page: This Year"]:::page
      CommitteesTY["Committees"]:::component
      Pricing["Pricing"]:::component
      Venues["Venues"]:::component
      Schedule["Schedule"]:::component
      ThisYear --> CommitteesTY
      ThisYear --> Pricing
      ThisYear --> Venues
      ThisYear --> Schedule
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
      end
  end

  %% =========================
  %% USER ROUTES
  %% =========================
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
        DashboardMain["Dashboard Logic<br/>(Delegate/Chair Apply,<br/>Payment Widget)"]:::component
        
        ApplyPage["Page: Apply"]:::page
        ApplyLogic["Comp: Apply Logic"]:::component
        ApplyWidget["Comp: Apply Widget"]:::component
        
        ApplicationsPage["Page: Applications"]:::page
        ApplicationsList["Comp: App List"]:::component
        
        PaymentPage["Page: Payment"]:::page
        PaymentWidget["Comp: Payment Widget"]:::component
        
        subgraph AdminAuthPages["Admin Protected Pages"]
            AdminUsersPage["Page: Admin Users"]:::page
            UsersAdmin["Comp: Users Table"]:::component
            
            AdminAppsPage["Page: See All User Applications"]:::page
            AppsAdmin["Comp: Apps Table"]:::component
            end
      end
      
      %% Connection between Pages and Shell Layout
      DashboardPage -.->|Wrapped by| AppShell
      ApplyPage -.->|Wrapped by| AppShell
      ApplicationsPage -.->|Wrapped by| AppShell
      PaymentPage -.->|Wrapped by| AppShell
      AdminUsersPage -.->|Wrapped by| AppShell
      AdminAppsPage -.->|Wrapped by| AppShell

      %% Component Connections
      DashboardPage --> DashboardMain
      ApplyPage --> ApplyLogic
      ApplyLogic --> ApplyWidget
      ApplyLogic --> PaymentWidget
      ApplicationsPage --> ApplicationsList
      PaymentPage --> PaymentWidget
      AdminUsersPage --> UsersAdmin
      AdminAppsPage --> AppsAdmin
    end
  end

  %% =========================
  %% NAVIGATION EDGES
  %% =========================
  
  %% Header Nav
  Header -.->|Link| AboutPage
  Header -.->|Link| ThisYear
  Header -.->|Link| FAQPage
  Header -.->|Link| LoginPage
  Header -.->|Link| SignupPage
  Header -.->|Link| DashboardPage

  %% Footer Nav
  Footer -.->|Link| AboutPage
  Footer -.->|Link| ThisYear
  Footer -.->|Link| FAQPage
  Footer -.->|Link| Privacy
  Footer -.->|Link| TOS

  %% CTA Flows
  Hero -.->|CTA| SignupPage
  Hero -.->|CTA| LoginPage
  LoginCmp -.->|Success| DashboardPage
  SignupCmp -.->|Success| DashboardPage

  %% Sidebar Nav
  AppSidebar -.->|Nav| DashboardPage
  AppSidebar -.->|Nav| ApplyPage
  AppSidebar -.->|Nav| ApplicationsPage
  AppSidebar -.->|Nav| PaymentPage
  AppSidebar -.->|Admin Nav| AdminUsersPage
  AppSidebar -.->|Admin Nav| AdminAppsPage
