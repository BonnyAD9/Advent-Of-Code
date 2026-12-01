module Main exposing (main)

import Browser
import Html exposing (Html, button, div, text, textarea)
import Html.Events exposing (onClick, onInput)
import Dict exposing (Dict)

main : Program () Model Msg
main = Browser.sandbox { init = init, update = update, view = view }

type alias Model =
    { data : String
    , output : Int
    }

init : Model
init = Model "" 0

type Msg
    = InputChange String
    | Part1
    | Part2

update : Msg -> Model -> Model
update msg model =
    case msg of
        InputChange data -> { model | data = data }
        Part1 -> { model | output = part1 model.data }
        Part2 -> { model | output = part2 model.data }

view : Model -> Html Msg
view model =
    div []
        [ textarea [ onInput InputChange ] []
        , div []
            [ button [ onClick Part1 ] [ text "Part 1" ]
            , button [ onClick Part2 ] [ text "Part 2" ]
            ]
        , text (String.fromInt model.output)
        ]

part1 : String -> Int
part1 d = String.split "\n" d
    |> List.filterMmap String.toInt
    |> histogram
    |> Dict.toList
    |> List.sortWith (\(_, a) (_, b) -> compare b a)
    |> List.take 3
    |> List.map Tuple.first
    |> List.foldr (*) 1

histogram : List Int -> Dict Int Int
histogram = List.foldr (\i d -> Dict.update i madd1 d) Dict.empty

madd1 : Maybe Int -> Maybe Int
madd1 m = Maybe.Just (1 + Maybe.withDefault 0 m)

part2 : String -> Int
part2 d = String.split "\n" d
    |> List.filterMmap String.toInt
    |> histogram
    |> Dict.toList
    |> List.sortBy Tuple.second
    |> List.take 3
    |> List.map Tuple.first
    |> List.foldr (*) 1