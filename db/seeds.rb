# Nettoyage
Attendance.destroy_all
Event.destroy_all
User.destroy_all

# --- Utilisateurs ---
# Devise gère encrypted_password : on passe simplement password en clair.

# Un administrateur du site
admin = User.create!(
  email: "admin@yopmail.com",
  password: "foobar123",
  first_name: "Super",
  last_name:  "Admin",
  description: "L'équipe d'EventFreeka.",
  admin: true
)

mira = User.create!(
  email: "mira@yopmail.com",
  password: "foobar123",
  first_name: "Mira",
  last_name:  "Doe",
  description: "Organise les meilleurs concerts du quartier."
)

karl = User.create!(
  email: "karl@yopmail.com",
  password: "foobar123",
  first_name: "Karl",
  last_name:  "Smith",
  description: "Passionné de tech, fan d'afterworks."
)

lea = User.create!(
  email: "lea@yopmail.com",
  password: "foobar123",
  first_name: "Léa",
  last_name:  "Martin",
  description: "Toujours partante pour un cours de yoga."
)

# --- Événements ---
event1 = Event.create!(
  start_date:  3.days.from_now,
  duration:    120,
  title:       "Soirée Ruby on Rails",
  description: "Une soirée chill pour échanger autour de Rails 8, autour d'une pizza.",
  price:       10,
  location:    "Cotonou — Cadjehoun",
  admin:       mira,
  validated:   true
)

event2 = Event.create!(
  start_date:  10.days.from_now,
  duration:    180,
  title:       "Atelier Yoga & Détente",
  description: "Un atelier complet de yoga pour débutants, suivi d'une séance de méditation guidée.",
  price:       15,
  location:    "Cotonou — Haie Vive",
  admin:       lea,
  validated:   true
)

event3 = Event.create!(
  start_date:  21.days.from_now,
  duration:    90,
  title:       "Hackathon Web",
  description: "Une matinée pour prototyper une idée web en équipes. Petit-déj offert.",
  price:       5,
  location:    "Cotonou — Akpakpa",
  admin:       karl,
  validated:   true
)

# Un événement gratuit (déjà validé)
event4 = Event.create!(
  start_date:  5.days.from_now,
  duration:    60,
  title:       "Apéro communauté",
  description: "On se retrouve pour un apéro gratuit et ouvert à tous. Ramène ta bonne humeur !",
  price:       0,
  location:    "Cotonou — Ganhi",
  admin:       mira,
  validated:   true
)

# Un événement EN ATTENTE de validation (pour tester le dashboard admin)
event5 = Event.create!(
  start_date:  15.days.from_now,
  duration:    120,
  title:       "Concert Reggae",
  description: "Une soirée reggae avec des artistes locaux et internationaux. Ambiance garantie.",
  price:       8,
  location:    "Cotonou — Fidjrossè",
  admin:       lea,
  validated:   nil
)

# --- Participations ---
Attendance.create!(user: karl, event: event1, stripe_customer_id: "cus_demo_karl_1")
Attendance.create!(user: lea,  event: event1, stripe_customer_id: "cus_demo_lea_1")
Attendance.create!(user: mira, event: event3, stripe_customer_id: "cus_demo_mira_1")

puts "✅ Seeds chargés :"
puts "   - #{User.count} utilisateurs"
puts "   - #{Event.count} événements"
puts "   - #{Attendance.count} participations"
puts ""
puts "🔑 Comptes de test :"
puts "   - admin@yopmail.com  (ADMIN du site)"
puts "   - mira@yopmail.com  /  karl@yopmail.com  /  lea@yopmail.com"
puts "   Mot de passe pour tous : foobar123"
