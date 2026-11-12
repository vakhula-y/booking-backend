from my_project.utils.db import db


class Role(db.Model):
    __tablename__ = 'roles'
    role_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    role_name = db.Column(db.String(50), nullable=False)
    users = db.relationship('User', backref='role', lazy=True)

    def to_dict(self):
        return {
            'role_id': self.role_id,
            'role_name': self.role_name
        }


class User(db.Model):
    __tablename__ = 'users'
    user_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    first_name = db.Column(db.String(50), nullable=False)
    last_name = db.Column(db.String(50), nullable=False)
    email = db.Column(db.String(100), nullable=False, unique=True)
    password_hash = db.Column(db.String(255), nullable=False)
    role_id = db.Column(db.Integer, db.ForeignKey('roles.role_id'))

    def to_dict(self):
        return {
            'user_id': self.user_id,
            'first_name': self.first_name,
            'last_name': self.last_name,
            'email': self.email,
            'role_id': self.role_id
        }


class HotelChain(db.Model):
    __tablename__ = 'hotel_chains'
    chain_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    chain_name = db.Column(db.String(100), nullable=False)
    headquarters_country = db.Column(db.String(50))

    def to_dict(self):
        return {
            'chain_id': self.chain_id,
            'chain_name': self.chain_name,
            'headquarters_country': self.headquarters_country
        }


class Location(db.Model):
    __tablename__ = 'locations'
    location_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    country = db.Column(db.String(50), nullable=False)
    city = db.Column(db.String(50), nullable=False)
    address = db.Column(db.String(255))
    hotels = db.relationship('Hotel', backref='location', lazy=True)

    def to_dict(self):
        return {
            'location_id': self.location_id,
            'country': self.country,
            'city': self.city,
            'address': self.address
        }


class Hotel(db.Model):
    __tablename__ = 'hotels'
    hotel_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    hotel_name = db.Column(db.String(100), nullable=False)
    chain_id = db.Column(db.Integer, db.ForeignKey('hotel_chains.chain_id'))
    location_id = db.Column(db.Integer, db.ForeignKey('locations.location_id'))
    stars = db.Column(db.Integer)

    def to_dict(self):
        return {
            'hotel_id': self.hotel_id,
            'hotel_name': self.hotel_name,
            'chain_id': self.chain_id,
            'location_id': self.location_id,
            'stars': self.stars
        }


class Review(db.Model):
    __tablename__ = 'reviews'
    review_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    user_id = db.Column(db.Integer, db.ForeignKey('users.user_id'))
    hotel_id = db.Column(db.Integer, db.ForeignKey('hotels.hotel_id'))
    rating = db.Column(db.Integer)
    comment = db.Column(db.Text)

    user = db.relationship('User', backref='reviews')
    hotel = db.relationship('Hotel', backref='reviews')

    def to_dict(self):
        return {
            'review_id': self.review_id,
            'user_id': self.user_id,
            'hotel_id': self.hotel_id,
            'rating': self.rating,
            'comment': self.comment
        }