-- Supabase Database Schema for Travel Mobile App

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- 1. profiles table
create table if not exists public.profiles (
    id uuid references auth.users on delete cascade primary key,
    username text not null,
    email text not null,
    avatar_url text,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 2. destinations table
create table if not exists public.destinations (
    id uuid default gen_random_uuid() primary key,
    name text not null,
    country text not null,
    city text not null,
    description text not null,
    image_url text not null,
    rating double precision default 0.0 not null constraint rating_range check (rating >= 0.0 and rating <= 5.0),
    travel_tips text,
    latitude double precision,
    longitude double precision,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 3. favorites table
create table if not exists public.favorites (
    id uuid default gen_random_uuid() primary key,
    user_id uuid references auth.users on delete cascade not null,
    destination_id uuid references public.destinations on delete cascade not null,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null,
    constraint unique_user_destination unique (user_id, destination_id)
);

-- 4. bookings table
create table if not exists public.bookings (
    id uuid default gen_random_uuid() primary key,
    user_id uuid references auth.users on delete cascade not null,
    destination_id uuid references public.destinations on delete cascade not null,
    check_in_date timestamp with time zone not null,
    check_out_date timestamp with time zone not null,
    travelers integer not null constraint travelers_range check (travelers >= 1 and travelers <= 10),
    package_type text not null constraint package_type_valid check (package_type in ('basic', 'premium', 'luxury')),
    total_price numeric(10, 2) not null constraint total_price_positive check (total_price > 0),
    status text default 'confirmed' not null constraint booking_status_valid check (status in ('confirmed', 'cancelled')),
    created_at timestamp with time zone default timezone('utc'::text, now()) not null,
    constraint valid_booking_dates check (check_out_date > check_in_date)
);

-- Enable Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.destinations enable row level security;
alter table public.favorites enable row level security;
alter table public.bookings enable row level security;

-- RLS Policies

-- Profiles:
-- Anyone can read profiles (useful for displays)
create policy "Allow public read access to profiles" on public.profiles
    for select using (true);

-- Users can only update their own profile
create policy "Allow updates to own profile" on public.profiles
    for update using (auth.uid() = id);

-- Destinations:
-- Anyone can read destinations
create policy "Allow public read access to destinations" on public.destinations
    for select using (true);

-- Favorites:
-- Authenticated users can read their own favorites
create policy "Allow users to read own favorites" on public.favorites
    for select using (auth.uid() = user_id);

-- Authenticated users can insert their own favorites
create policy "Allow users to insert own favorites" on public.favorites
    for insert with check (auth.uid() = user_id);

-- Authenticated users can delete their own favorites
create policy "Allow users to delete own favorites" on public.favorites
    for delete using (auth.uid() = user_id);

-- Bookings:
-- Authenticated users can read their own bookings
create policy "Allow users to read own bookings" on public.bookings
    for select using (auth.uid() = user_id);

-- Authenticated users can create their own bookings
create policy "Allow users to insert own bookings" on public.bookings
    for insert with check (auth.uid() = user_id);

-- Authenticated users can update their own bookings
create policy "Allow users to update own bookings" on public.bookings
    for update using (auth.uid() = user_id);

-- Trigger to automatically create a profile after a user signs up
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, username, email, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'username', split_part(new.email, '@', 1)),
    new.email,
    new.raw_user_meta_data->>'avatar_url'
  );
  return new;
end;
$$ language plpgsql security definer;

create or replace trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Indexes for search/query optimization
create index if not exists favorites_user_id_idx on public.favorites(user_id);
create index if not exists favorites_destination_id_idx on public.favorites(destination_id);
create index if not exists destinations_rating_idx on public.destinations(rating desc);
create index if not exists bookings_user_id_idx on public.bookings(user_id);
create index if not exists bookings_destination_id_idx on public.bookings(destination_id);

-- Seed Data (12 travel destinations with real Unsplash images)
insert into public.destinations (name, country, city, description, image_url, rating, travel_tips, latitude, longitude)
values
('Eiffel Tower', 'France', 'Paris', 'One of the world''s most recognizable landmarks, the Eiffel Tower is a wrought-iron lattice tower on the Champ de Mars in Paris, named after the engineer Gustave Eiffel.', 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?auto=format&fit=crop&w=1200&q=80', 4.8, 'Book tickets online at least a month in advance to avoid long queues. Visit at sunset for spectacular views and the hourly sparkling lights show.', 48.8584, 2.2945),

('Mount Fuji', 'Japan', 'Kyoto', 'Mount Fuji is an active stratovolcano that lies about 100 kilometers southwest of Tokyo. It is the tallest peak in Japan and a sacred symbol of the country.', 'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?auto=format&fit=crop&w=1200&q=80', 4.9, 'The official climbing season is from early July to early September. For photography, Lake Kawaguchiko offers the best reflection views, especially in spring during cherry blossom season.', 35.3606, 138.7274),

('Ubud Monkey Forest', 'Indonesia', 'Bali', 'The Sacred Monkey Forest Sanctuary is an ecological reserve and temple complex in Ubud, Bali. It is home to over 1,000 long-tailed Macaques.', 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?auto=format&fit=crop&w=1200&q=80', 4.5, 'Keep your belongings secure. Do not bring plastic bags or food into the forest, and avoid making direct eye contact with the monkeys as they can perceive it as a threat.', -8.5194, 115.2606),

('Times Square', 'United States', 'New York', 'Times Square is a major commercial intersection, tourist destination, entertainment center, and neighborhood in Midtown Manhattan, New York City.', 'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?auto=format&fit=crop&w=1200&q=80', 4.6, 'Visit late at night when the crowds are thinner, but the neon lights are just as bright. Combine with a Broadway show for the classic NYC experience.', 40.7580, -73.9855),

('Oia Caldera', 'Greece', 'Santorini', 'Oia is a scenic village on the cliffs of Santorini, famous for its whitewashed houses carved into the rugged clifftops, overlooking a vast caldera filled with water.', 'https://images.unsplash.com/photo-1613395877344-13d4a8e0d49e?auto=format&fit=crop&w=1200&q=80', 4.9, 'Position yourself near the castle ruins for the best sunset views, but arrive 2 hours early to secure a spot. Wear comfortable shoes as there are many steps.', 36.4618, 25.3753),

('Burj Khalifa', 'United Arab Emirates', 'Dubai', 'The Burj Khalifa is the world''s tallest building, standing at a staggering 828 meters. It features observation decks, luxury apartments, and the Armani Hotel.', 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?auto=format&fit=crop&w=1200&q=80', 4.7, 'The sunset slot (4:00 PM - 6:00 PM) is the most expensive but offers the best views. Book "At the Top Sky" tickets to skip the lines and access the 148th floor.', 25.1972, 55.2744),

('Machu Picchu', 'Peru', 'Cusco', 'Machu Picchu is a 15th-century Inca citadel located in the Eastern Cordillera of southern Peru on a 2,430-meter mountain ridge.', 'https://images.unsplash.com/photo-1587595431973-160d0d94add1?auto=format&fit=crop&w=1200&q=80', 4.9, 'Spend a few days in Cusco (3,400m) beforehand to acclimate to the altitude. Drink plenty of coca tea and book your entrance ticket months in advance.', -13.1631, -72.5450),

('Overwater Bungalows', 'Maldives', 'Male', 'The Maldives is a tropical nation in the Indian Ocean composed of 26 ring-shaped atolls, which are made up of more than 1,000 coral islands.', 'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?auto=format&fit=crop&w=1200&q=80', 4.9, 'Speedboat transfers are cheaper, but seaplanes offer an unforgettable scenic view of the atolls. Opt for an all-inclusive package, as food and drinks on private islands are highly priced.', 3.2028, 73.2207),

('The Colosseum', 'Italy', 'Rome', 'The Colosseum is an oval amphitheater in the center of the city of Rome, Italy, just east of the Roman Forum. It is the largest ancient amphitheater ever built.', 'https://images.unsplash.com/photo-1552832230-c0197dd311b5?auto=format&fit=crop&w=1200&q=80', 4.8, 'Buy a combined ticket with the Roman Forum and Palatine Hill to bypass the main ticket booth line. A guided tour of the underground levels is highly recommended.', 41.8902, 12.4922),

('Blue Lagoon', 'Iceland', 'Grindavik', 'The Blue Lagoon is a geothermal spa located in a lava field in southwestern Iceland. The warm waters are rich in minerals like silica and sulfur.', 'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?auto=format&fit=crop&w=1200&q=80', 4.7, 'Apply the complimentary hair conditioner generously before entering the water, as the silica can dry out your hair. Booking weeks in advance is mandatory.', 63.8792, -22.4497),

('Table Mountain', 'South Africa', 'Cape Town', 'Table Mountain is a flat-topped mountain forming a prominent landmark overlooking the city of Cape Town in South Africa.', 'https://images.unsplash.com/photo-1580618672591-eb180b1a973f?auto=format&fit=crop&w=1200&q=80', 4.8, 'Check the weather forecast and cableway status before heading up; strong winds often close the cable car. The hike up via Platteklip Gorge takes about 2-3 hours.', -33.9628, 18.4098),

('Fushimi Inari Shrine', 'Japan', 'Kyoto', 'Fushimi Inari Shrine is an important Shinto shrine in southern Kyoto. It is famous for its thousands of vermilion torii gates, which span a network of trails.', 'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?auto=format&fit=crop&w=1200&q=80', 4.9, 'To avoid the massive crowds, visit very early in the morning (before 7:30 AM) or at night when the paths are atmospheric and illuminated. The full hike takes 2-3 hours.', 34.9671, 135.7727);
