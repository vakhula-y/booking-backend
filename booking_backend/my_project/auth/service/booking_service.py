from my_project.auth.dao.booking_dao import BookingDAO


class BookingService:
    @staticmethod
    def get_all_hotels():
        return [h.to_dict() for h in BookingDAO.get_all_hotels()]

    @staticmethod
    def get_hotel(hotel_id):
        hotel = BookingDAO.get_hotel_by_id(hotel_id)
        return hotel.to_dict() if hotel else None

    @staticmethod
    def create_hotel(data):
        hotel = BookingDAO.create_hotel(data)
        return hotel.to_dict()

    @staticmethod
    def update_hotel(hotel_id, data):
        hotel = BookingDAO.update_hotel(hotel_id, data)
        return hotel.to_dict() if hotel else None

    @staticmethod
    def delete_hotel(hotel_id):
        return BookingDAO.delete_hotel(hotel_id)

    @staticmethod
    def get_locations_with_hotels():
        return BookingDAO.get_hotels_by_locations()

    @staticmethod
    def get_users_with_reviewed_hotels():
        return BookingDAO.get_user_hotels_via_reviews()