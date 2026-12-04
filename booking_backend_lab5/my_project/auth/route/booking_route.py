from flask import Blueprint
from my_project.auth.controller.booking_controller import BookingController

booking_bp = Blueprint('booking', __name__, url_prefix='/api')

booking_bp.route('/hotels', methods=['GET'])(BookingController.get_hotels)
booking_bp.route('/hotels/<int:hotel_id>', methods=['GET'])(BookingController.get_hotel)
booking_bp.route('/hotels', methods=['POST'])(BookingController.add_hotel)
booking_bp.route('/hotels/<int:hotel_id>', methods=['PUT'])(BookingController.update_hotel)
booking_bp.route('/hotels/<int:hotel_id>', methods=['DELETE'])(BookingController.delete_hotel)

# M:1 та M:M маршрути
booking_bp.route('/locations/hotels', methods=['GET'])(BookingController.get_m1_locations_hotels)
booking_bp.route('/users/hotels', methods=['GET'])(BookingController.get_mm_users_hotels)

booking_bp.route('/procedures/perks', methods=['POST'])(BookingController.add_perk)
booking_bp.route('/procedures/reviews', methods=['POST'])(BookingController.link_user_hotel_review)
booking_bp.route('/procedures/nonames', methods=['POST'])(BookingController.insert_ten_nonames)
booking_bp.route('/procedures/avg-perk-price/<int:hotel_id>', methods=['GET'])(BookingController.get_avg_perk_price)
booking_bp.route('/procedures/split-hotels', methods=['POST'])(BookingController.split_hotels_cursor)