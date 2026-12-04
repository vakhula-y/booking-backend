from sqlalchemy import text
from my_project.utils.db import db
from my_project.auth.domain.models import Hotel, Location, User


class BookingDAO:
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

    @staticmethod
    def call_add_perk(hotel_id, perk_title, perk_price):
        db.session.execute(
            text("CALL sp_add_hotel_perk(:h_id, :title, :price)"),
            {"h_id": hotel_id, "title": perk_title, "price": perk_price}
        )
        db.session.commit()
        return {"status": "perk added"}

    @staticmethod
    def call_link_user_hotel_review(first_name, last_name, hotel_name, rating, comment):
        db.session.execute(
            text("CALL sp_link_user_hotel_review(:fn, :ln, :hn, :rating, :comment)"),
            {
                "fn": first_name,
                "ln": last_name,
                "hn": hotel_name,
                "rating": rating,
                "comment": comment
            }
        )
        db.session.commit()
        return {"status": "review linked"}

    @staticmethod
    def call_insert_ten_nonames(hotel_id, start_num):
        db.session.execute(
            text("CALL sp_insert_ten_nonames(:h_id, :start_num)"),
            {"h_id": hotel_id, "start_num": start_num}
        )
        db.session.commit()
        return {"status": "10 noname rows inserted"}

    @staticmethod
    def call_get_avg_perk_price(hotel_id):
        row = db.session.execute(
            text("CALL sp_get_avg_perk_price(:h_id)"),
            {"h_id": hotel_id}
        ).fetchone()
        if not row:
            return None
        return {"hotel_id": row[0], "avg_perk_price": float(row[1])}

    @staticmethod
    def call_split_hotels_cursor():
        row = db.session.execute(
            text("CALL sp_split_hotels_cursor()")
        ).fetchone()
        db.session.commit()
        if not row:
            return None
        return {"table_one": row[0], "table_two": row[1]}