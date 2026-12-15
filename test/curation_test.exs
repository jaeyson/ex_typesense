defmodule CurationTest do
  use ExUnit.Case, async: true

  alias ExTypesense.TestSchema.House
  alias OpenApiTypesense.ApiResponse
  alias OpenApiTypesense.Connection
  alias OpenApiTypesense.SearchOverride
  alias OpenApiTypesense.SearchOverrideDeleteResponse
  alias OpenApiTypesense.SearchOverridesResponse

  setup_all do
    conn = Connection.new()
    map_conn = %{api_key: "xyz", host: "localhost", port: 8108, scheme: "http"}
    name = "brands"

    schema = %{
      name: "curate_companies",
      fields: [
        %{name: "company_name", type: "string"},
        %{name: "curate_companies_id", type: "int32"},
        %{name: "country", type: "string"}
      ],
      default_sorting_field: "curate_companies_id"
    }

    ExTypesense.create_collection(schema)
    ExTypesense.create_collection(House)

    on_exit(fn ->
      ExTypesense.drop_collection(schema.name)
      ExTypesense.drop_collection(House)
    end)

    %{schema_name: name, schema: schema, conn: conn, map_conn: map_conn}
  end

  @tag ["30.1": true, "30.0": true]
  test "error (v30.0): deprecated function for upsert search override", %{
    schema_name: schema_name
  } do
    override_id = "customize-loca-cola"

    body =
      %{
        "rule" => %{
          "query" => "Loca Cola",
          "match" => "exact"
        },
        "includes" => [
          %{"id" => "422", "position" => 1},
          %{"id" => "54", "position" => 2}
        ],
        "excludes" => [
          %{"id" => "287"}
        ]
      }

    error = {:error, %ApiResponse{message: "Not Found"}}
    assert ^error = ExTypesense.upsert_override(schema_name, override_id, body)
    assert ^error = ExTypesense.upsert_override(schema_name, override_id, body, [])
    assert ^error = ExTypesense.upsert_override(House, override_id, body)
    assert ^error = ExTypesense.upsert_override(House, override_id, body, [])
  end

  @tag ["30.1": true, "30.0": true]
  test "error (v30.0): deprecated function for get search override", %{
    schema: schema
  } do
    name = "cust-company"
    error = {:error, %ApiResponse{message: "Not Found"}}
    assert ^error = ExTypesense.get_override(schema.name, name)
    assert ^error = ExTypesense.get_override(schema.name, name, [])
    assert ^error = ExTypesense.get_override(House, name)
    assert ^error = ExTypesense.get_override(House, name, [])
  end

  @tag ["30.1": true, "30.0": true]
  test "error (v30.0): deprecated function for list collection overrides", %{
    schema_name: schema_name
  } do
    error = {:error, %ApiResponse{message: "Not Found"}}
    assert ^error = ExTypesense.list_overrides(schema_name)
    assert ^error = ExTypesense.list_overrides(schema_name, [])
    assert ^error = ExTypesense.list_overrides(House)
    assert ^error = ExTypesense.list_overrides(House, [])
  end

  @tag ["30.1": true, "30.0": true]
  test "error (v30.0): deprecated function for delete search override", %{
    schema_name: schema_name
  } do
    error = {:error, %ApiResponse{message: "Not Found"}}
    assert ^error = ExTypesense.delete_override(schema_name, "test")
    assert ^error = ExTypesense.delete_override(schema_name, "test", [])
    assert ^error = ExTypesense.delete_override(House, "test")
    assert ^error = ExTypesense.delete_override(House, "test", [])
  end

  @tag ["29.1": true, "29.0": true, "28.0": true, "27.1": true, "27.0": true, "26.0": true]
  test "success: get override", %{schema: schema, conn: conn, map_conn: map_conn} do
    body =
      %{
        "rule" => %{
          "query" => "Grocter and Pamble",
          "match" => "exact"
        },
        "includes" => [
          %{"id" => "2", "position" => 44},
          %{"id" => "4", "position" => 10}
        ],
        "excludes" => [
          %{"id" => "117"}
        ]
      }

    name = "cust-company"

    assert {:ok, %SearchOverride{id: ^name}} =
             ExTypesense.upsert_override(schema.name, name, body)

    assert {:ok, _} = ExTypesense.upsert_override(schema.name, name, body, [])
    assert {:ok, _} = ExTypesense.upsert_override(schema.name, name, body, conn: conn)
    assert {:ok, _} = ExTypesense.upsert_override(schema.name, name, body, conn: map_conn)

    assert {:ok, %SearchOverride{id: ^name}} =
             ExTypesense.upsert_override(House, name, body)

    assert {:ok, _} = ExTypesense.upsert_override(House, name, body, [])
    assert {:ok, _} = ExTypesense.upsert_override(House, name, body, conn: conn)
    assert {:ok, _} = ExTypesense.upsert_override(House, name, body, conn: map_conn)

    assert {:ok, %SearchOverride{id: ^name}} = ExTypesense.get_override(schema.name, name)
    assert {:ok, _} = ExTypesense.get_override(schema.name, name, [])
    assert {:ok, _} = ExTypesense.get_override(schema.name, name, conn: conn)
    assert {:ok, _} = ExTypesense.get_override(schema.name, name, conn: map_conn)

    assert {:ok, %SearchOverride{id: ^name}} = ExTypesense.get_override(House, name)
    assert {:ok, _} = ExTypesense.get_override(House, name, [])
    assert {:ok, _} = ExTypesense.get_override(House, name, conn: conn)
    assert {:ok, _} = ExTypesense.get_override(House, name, conn: map_conn)
  end

  @tag ["29.1": true, "29.0": true, "28.0": true, "27.1": true, "27.0": true, "26.0": true]
  test "success: list all overrides", %{schema: schema, conn: conn, map_conn: map_conn} do
    assert {:ok, %SearchOverridesResponse{}} = ExTypesense.list_overrides(schema.name)
    assert {:ok, _} = ExTypesense.list_overrides(schema.name, [])
    assert {:ok, _} = ExTypesense.list_overrides(schema.name, conn: conn)
    assert {:ok, _} = ExTypesense.list_overrides(schema.name, conn: map_conn)

    assert {:ok, %SearchOverridesResponse{}} = ExTypesense.list_overrides(House)
    assert {:ok, _} = ExTypesense.list_overrides(House, [])
    assert {:ok, _} = ExTypesense.list_overrides(House, conn: conn)
    assert {:ok, _} = ExTypesense.list_overrides(House, conn: map_conn)
  end

  @tag ["29.1": true, "29.0": true, "28.0": true, "27.1": true, "27.0": true, "26.0": true]
  test "success: delete override", %{schema: schema, conn: conn, map_conn: map_conn} do
    body =
      %{
        "rule" => %{
          "query" => "duplex",
          "match" => "exact"
        },
        "includes" => [
          %{"id" => "21", "position" => 307},
          %{"id" => "82", "position" => 97}
        ],
        "excludes" => [
          %{"id" => "256"}
        ]
      }

    name = "cust-house"

    assert {:ok, %SearchOverride{id: ^name}} =
             ExTypesense.upsert_override(schema.name, name, body)

    assert {:ok, %SearchOverrideDeleteResponse{id: ^name}} =
             ExTypesense.delete_override(schema.name, name)

    assert {:error, %ApiResponse{message: "Could not find that `id`."}} =
             ExTypesense.delete_override(schema.name, name, [])

    assert {:error, _} = ExTypesense.delete_override(schema.name, name, conn: conn)
    assert {:error, _} = ExTypesense.delete_override(schema.name, name, conn: map_conn)

    assert {:ok, %SearchOverride{id: ^name}} =
             ExTypesense.upsert_override(House, name, body)

    assert {:ok, %SearchOverrideDeleteResponse{id: ^name}} =
             ExTypesense.delete_override(House, name)

    assert {:error, %ApiResponse{message: "Could not find that `id`."}} =
             ExTypesense.delete_override(House, name, [])

    assert {:error, _} = ExTypesense.delete_override(House, name, conn: conn)
    assert {:error, _} = ExTypesense.delete_override(House, name, conn: map_conn)
  end
end
