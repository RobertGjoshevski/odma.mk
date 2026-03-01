# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# To grant featured credits to a user (e.g. in Rails console):
#   user = User.find_by(email_address: "seller@example.com")
#   user.update!(featured_credits: 5)
#   # Or increment: user.increment!(:featured_credits, 5)
#
# To change tier: user.update!(tier: User::TIER_BASIC)  # or TIER_PRO
