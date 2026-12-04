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
    def get_m1_locations_hotels():
        return BookingDAO.get_hotels_by_locations()

    @staticmethod
    def get_mm_users_hotels():
        return BookingDAO.get_user_hotels_via_reviews()

    @staticmethod
    def add_perk(data):
        return BookingDAO.call_add_perk(
            data["hotel_id"],
            data["perk_title"],
            data.get("perk_price", 0.0)
        )

    @staticmethod
    def link_user_hotel_review(data):
        return BookingDAO.call_link_user_hotel_review(
            data["first_name"],
            data["last_name"],
            data["hotel_name"],
            data["rating"],
            data.get("comment", "")
        )

    @staticmethod
    def insert_ten_nonames(data):
        return BookingDAO.call_insert_ten_nonames(
            data["hotel_id"],
            data.get("start_num", 1)
        )

    @staticmethod
    def get_avg_perk_price(hotel_id):
        return BookingDAO.call_get_avg_perk_price(hotel_id)

    @staticmethod
    def split_hotels_cursor():
        return BookingDAO.call_split_hotels_cursor()