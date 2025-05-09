
class GetUserModelResponse {
    List<Module>? modules;

    GetUserModelResponse({
        this.modules,
    });

    factory GetUserModelResponse.fromJson(Map<String, dynamic> json) => GetUserModelResponse(
        modules: json["modules"] == null ? [] : List<Module>.from(json["modules"]!.map((x) => Module.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "modules": modules == null ? [] : List<dynamic>.from(modules!.map((x) => x.toJson())),
    };
}

class Module {
    String? id;
    String? name;
    String? description;

    Module({
        this.id,
        this.name,
        this.description,
    });

    factory Module.fromJson(Map<String, dynamic> json) => Module(
        id: json["id"],
        name: json["name"],
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
    };
}
