# db/seeds.rb

require "faker"

puts "Destroying old data..."

Like.destroy_all if defined?(Like)
Comment.destroy_all if defined?(Comment)
Post.destroy_all
User.destroy_all

puts "Creating users..."

users = []

20.times do
  users << User.create!(
    name: Faker::Name.name,
    email: Faker::Internet.unique.email,
    password: "password123",
    password_confirmation: "password123",
    created_at: rand(1..30).days.ago
  )
end

puts "Creating posts..."

posts = []

100.times do
  user = users.sample

  posts << Post.create!(
    user: user,
    content: Faker::Lorem.paragraph(sentence_count: rand(2..6)),
    created_at: rand(1..30).days.ago
  )
end

puts "Creating comments..."

200.times do
  Comment.create!(
    user: users.sample,
    post: posts.sample,
    content: Faker::Lorem.sentence(word_count: rand(5..15)),
    created_at: rand(1..30).days.ago
  )
end

if defined?(Like)
  puts "Creating likes..."

  300.times do
    user = users.sample
    post = posts.sample

    next if Like.exists?(user: user, post: post)

    Like.create!(
      user: user,
      post: post
    )
  end
end

# FOLLOW SYSTEM
# Assumes:
# user.following << other_user
# OR Follow model exists

if defined?(Follow)
  puts "Creating follows..."

  100.times do
    follower = users.sample
    followed = users.sample

    next if follower == followed
    next if Follow.exists?(follower: follower, followed: followed)

    Follow.create!(
      follower: follower,
      followed: followed
    )
  end
  
elsif users.first.respond_to?(:following)
  puts "Creating follows through associations..."

  users.each do |user|
    rand(3..8).times do
      other_user = users.sample

      next if user == other_user
      next if user.following.include?(other_user)

      user.following << other_user
    end
  end
end

puts "Done seeding!"
puts "#{User.count} users created"
puts "#{Post.count} posts created"
puts "#{Comment.count} comments created"
puts "#{Like.count} likes created" if defined?(Like)
puts "#{Follow.count} follows created" if defined?(Follow)