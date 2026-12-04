from flask import request, jsonify
from my_project.auth.service.booking_service import BookingService


class BookingController:
    @staticmethod
    def get_hotels():
        return jsonify(BookingService.get_all_hotels()), 200

    @staticmethod
    def get_hotel(hotel_id):
        hotel = BookingService.get_hotel(hotel_id)
        if not hotel:
            return jsonify({'error': 'Hotel not found'}), 404
        return jsonify(hotel), 200

    @staticmethod
    def add_hotel():
        data = request.get_json()
        new_hotel = BookingService.create_hotel(data)
        return jsonify(new_hotel), 201

    @staticmethod
    def update_hotel(hotel_id):
        data = request.get_json()
        updated = BookingService.update_hotel(hotel_id, data)
        if not updated:
            return jsonify({'error': 'Hotel not found'}), 404
        return jsonify(updated), 200

    @staticmethod
    def delete_hotel(hotel_id):
        deleted = BookingService.delete_hotel(hotel_id)
        if not deleted:
            return jsonify({'error': 'Hotel not found'}), 404
        return jsonify({'message': 'Hotel deleted successfully'}), 200

    @staticmethod
    def get_m1_locations_hotels():
        return jsonify(BookingService.get_m1_locations_hotels()), 200

    @staticmethod
    def get_mm_users_hotels():
        return jsonify(BookingService.get_mm_users_hotels()), 200

    @staticmethod
    def add_perk():
        data = request.get_json()
        res = BookingService.add_perk(data)
        return jsonify(res), 201

    @staticmethod
    def link_user_hotel_review():
        data = request.get_json()
        res = BookingService.link_user_hotel_review(data)
        return jsonify(res), 201

    @staticmethod
    def insert_ten_nonames():
        data = request.get_json()
        res = BookingService.insert_ten_nonames(data)
        return jsonify(res), 201

    @staticmethod
    def get_avg_perk_price(hotel_id):
        res = BookingService.get_avg_perk_price(hotel_id)
        if not res:
            return jsonify({"error": "Not found"}), 404
        return jsonify(res), 200

    @staticmethod
    def split_hotels_cursor():
        res = BookingService.split_hotels_cursor()
        return jsonify(res), 200