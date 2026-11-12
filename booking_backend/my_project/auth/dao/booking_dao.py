from my_project.utils.db import db
from my_project.auth.domain.models import Hotel, Location, User, Review


class BookingDAO:
    # CRUD для таблиці hotels
    @staticmethod
    def get_all_hotels():
        return Hotel.query.all()

    @staticmethod
    def get_hotel_by_id(hotel_id):
        return Hotel.query.get(hotel_id)

    @staticmethod
    def create_hotel(data):
        hotel = Hotel(
            hotel_name=data['hotel_name'],
            chain_id=data.get('chain_id'),
            location_id=data.get('location_id'),
            stars=data.get('stars')
        )
        db.session.add(hotel)
        db.session.commit()
        return hotel

    @staticmethod
    def update_hotel(hotel_id, data):
        hotel = Hotel.query.get(hotel_id)
        if not hotel:
            return None
        if 'hotel_name' in data:
            hotel.hotel_name = data['hotel_name']
        if 'chain_id' in data:
            hotel.chain_id = data['chain_id']
        if 'location_id' in data:
            hotel.location_id = data['location_id']
        if 'stars' in data:
            hotel.stars = data['stars']
        db.session.commit()
        return hotel

    @staticmethod
    def delete_hotel(hotel_id):
        hotel = Hotel.query.get(hotel_id)
        if not hotel:
            return False
        db.session.delete(hotel)
        db.session.commit()
        return True

    # Зв'язок M:1 (для кожної локації вивести готелі, які в ній знаходяться)
    @staticmethod
    def get_hotels_by_locations():
        locations = Location.query.all()
        result = []
        for loc in locations:
            result.append({
                'location_id': loc.location_id,
                'country': loc.country,
                'city': loc.city,
                'address': loc.address,
                'hotels': [h.to_dict() for h in loc.hotels]
            })
        return result

    # Зв'язок M:M через стикувальну таблицю reviews (для кожного користувача вивести готелі, на які він залишив відгуки)
    @staticmethod
    def get_user_hotels_via_reviews():
        users = User.query.all()
        result = []
        for user in users:
            reviewed_hotels = []
            for rev in user.reviews:
                if rev.hotel:
                    hotel_info = rev.hotel.to_dict()
                    hotel_info['user_rating'] = rev.rating
                    hotel_info['user_comment'] = rev.comment
                    reviewed_hotels.append(hotel_info)
            result.append({
                'user_id': user.user_id,
                'first_name': user.first_name,
                'last_name': user.last_name,
                'reviewed_hotels': reviewed_hotels
            })
        return result