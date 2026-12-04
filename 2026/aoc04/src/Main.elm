module Main exposing (main)

import Browser
import Html exposing (Html, button, div, text, textarea)
import Html.Events exposing (onClick, onInput)
import Array exposing (Array)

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
update msg model = case msg of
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
part1 i = String.split "\n" i
    |> List.filter (\s -> String.isEmpty s |> not)
    |> List.map parseBarcode
    |> List.map barcodeInstrs
    |> List.sum

barcodeInstrs : List (Maybe Char) -> Int
barcodeInstrs bc = List.range 1 (List.length bc)
    |> List.filter (tryBarcodeLen bc)
    |> List.head
    |> Maybe.withDefault 0

tryBarcodeLen : List (Maybe Char) -> Int -> Bool
tryBarcodeLen bc l = tryBarcodeLenI bc (Array.repeat l Maybe.Nothing) 0

tryBarcodeLenI : List (Maybe Char) -> Array (Maybe Char) -> Int -> Bool
tryBarcodeLenI bc pi i =
    let
        ni = modBy (Array.length pi) (i + 1)
        ci = Array.get i pi |> Maybe.withDefault Maybe.Nothing
    in
        case bc of 
            [] -> True
            Maybe.Nothing::l -> tryBarcodeLenI l pi ni
            (Maybe.Just a)::l -> case ci of
                Maybe.Nothing ->
                    tryBarcodeLenI l (Array.set i (Maybe.Just a) pi) ni
                Maybe.Just c ->
                    if c == a then tryBarcodeLenI l pi ni else False

parseBarcode : String -> List (Maybe Char)
parseBarcode s = String.toList s
    |> List.map (\x -> if x == '?' then Maybe.Nothing else Maybe.Just x)

part2 : String -> Int
part2 i = String.replace "\n" "" i
    |> parseBarcode
    |> barcodeInstrs