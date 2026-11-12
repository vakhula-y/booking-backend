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