class Profile {
  String? sId;
  String? name;
  String? email;
  String? dob;
  String? gender;
  String? role;
  String? plan;
  int? iV;

  Profile(
      {this.sId,
        this.name,
        this.email,
        this.dob,
        this.gender,
        this.role,
        this.plan,
        this.iV});

  Profile.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    email = json['email'];
    dob = json['dob'];
    gender = json['gender'];
    role = json['role'];
    plan = json['plan'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['name'] = this.name;
    data['email'] = this.email;
    data['dob'] = this.dob;
    data['gender'] = this.gender;
    data['role'] = this.role;
    data['plan'] = this.plan;
    data['__v'] = this.iV;
    return data;
  }
}
