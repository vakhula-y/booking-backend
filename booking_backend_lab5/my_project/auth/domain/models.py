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
    role_id = db.Column(db.Integer, db.ForeignKey('roles.role_id'), nullable=False)
    first_name = db.Column(db.String(100), nullable=False)
    last_name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(150), nullable=False)
    reviews = db.relationship('Review', backref='user', lazy=True)

    def to_dict(self):
        return {
            'user_id': self.user_id,
            'role_id': self.role_id,
            'first_name': self.first_name,
            'last_name': self.last_name,
            'email': self.email
        }


class HotelChain(db.Model):
    __tablename__ = 'hotel_chains'
    chain_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    chain_name = db.Column(db.String(150), nullable=False)
    hotels = db.relationship('Hotel', backref='chain', lazy=True)

    def to_dict(self):
        return {
            'chain_id': self.chain_id,
            'chain_name': self.chain_name
        }


class Location(db.Model):
    __tablename__ = 'locations'
    location_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    country = db.Column(db.String(100), nullable=False)
    city = db.Column(db.String(100), nullable=False)
    address = db.Column(db.String(200), nullable=False)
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
    chain_id = db.Column(db.Integer, db.ForeignKey('hotel_chains.chain_id'))
    location_id = db.Column(db.Integer, db.ForeignKey('locations.location_id'))
    hotel_name = db.Column(db.String(150), nullable=False)
    stars = db.Column(db.Integer)
    reviews = db.relationship('Review', backref='hotel', lazy=True)

    def to_dict(self):
        return {
            'hotel_id': self.hotel_id,
            'chain_id': self.chain_id,
            'location_id': self.location_id,
            'hotel_name': self.hotel_name,
            'stars': self.stars
        }


class Review(db.Model):
    __tablename__ = 'reviews'
    review_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    user_id = db.Column(db.Integer, db.ForeignKey('users.user_id'), nullable=False)
    hotel_id = db.Column(db.Integer, db.ForeignKey('hotels.hotel_id'), nullable=False)
    rating = db.Column(db.Integer, nullable=False)
    comment = db.Column(db.String(255))

    def to_dict(self):
        return {
            'review_id': self.review_id,
            'user_id': self.user_id,
            'hotel_id': self.hotel_id,
            'rating': self.rating,
            'comment': self.comment
        }


class HotelPerkLab5(db.Model):
    __tablename__ = 'hotel_perks_lab5'
    perk_id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    hotel_id = db.Column(db.Integer, nullable=False)
    perk_title = db.Column(db.String(100), nullable=False)
    perk_price = db.Column(db.Numeric(10, 2), default=0.00)

    def to_dict(self):
        return {
            'perk_id': self.perk_id,
            'hotel_id': self.hotel_id,
            'perk_title': self.perk_title,
            'perk_price': float(self.perk_price) if self.perk_price is not None else 0.0
        }