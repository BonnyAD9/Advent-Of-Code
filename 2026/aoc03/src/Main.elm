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
part1 i =
    let
        (w, h, f) = readData i
    in
        totalSquares w h f

totalSquares : Int -> Int -> Array Bool -> Int
totalSquares w h f = List.range 0 (h - 1)
    |> List.map (\l -> squaresForLine w f l)
    |> List.sum

squaresForLine : Int -> Array Bool -> Int -> Int
squaresForLine w f l = List.range 0 (w - 1)
    |> List.map (\x -> squaresForPos w f x l)
    |> List.sum

squaresForPos : Int -> Array Bool -> Int -> Int -> Int
squaresForPos w f x y = List.range (x + 1) (w - 1)
    |> List.map (\x2 -> isSquare w f y x x2 |> boolToInt)
    |> List.sum

boolToInt : Bool -> Int
boolToInt b = if b then 1 else 0

isSquare : Int -> Array Bool -> Int -> Int -> Int -> Bool
isSquare w f l x x2 = arrGet w f x l
    && arrGet w f x2 l
    && arrGet w f x (l + x2 - x)
    && arrGet w f x2 (l + x2 - x)

arrGet : Int -> Array Bool -> Int -> Int -> Bool
arrGet w f x y = Array.get (w * y + x) f |> Maybe.withDefault False

readData : String -> (Int, Int, Array Bool)
readData s =
    let
        lines = String.split "\n" s
        width = List.head lines |> Maybe.withDefault "" |> String.length
        height = List.length lines
        res = List.concatMap String.toList lines
            |> List.map (\c -> c == '#')
            |> Array.fromList
    in
        (width, height, res)

part2 : String -> Int
part2 _ = 0
