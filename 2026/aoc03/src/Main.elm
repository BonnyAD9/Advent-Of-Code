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
part2 i =
    let
        (w, h, f) = readData i
    in
        totalSquares2 (Vec2 w h) f

type Vec2 = Vec2 Int Int

totalSquares2 : Vec2 -> Array Bool -> Int
totalSquares2 s f = listRange2d (Vec2 0 0) s
    |> List.map (\p -> if arrGet2 s f p then squaresForPos2 s f p else 0)
    |> List.sum

squaresForPos2 : Vec2 -> Array Bool -> Vec2 -> Int
squaresForPos2 s f p = vecsForPos s p |> List.map (\v -> isSquare2 s f p v |> boolToInt) |> List.sum

listRange2d : Vec2 -> Vec2 -> List Vec2
listRange2d (Vec2 sx sy) (Vec2 ex ey) = List.range sx ex
    |> List.concatMap (\x -> List.range sy ey |> List.map (Vec2 x))

vecsForPos : Vec2 -> Vec2 -> List Vec2
vecsForPos (Vec2 sx sy) (Vec2 px py) =
    let
        maxX = min (sx - px) sy
        maxYForX x = min (sy - py - x) px
    in
        List.range 1 (maxX + 1)
            |> List.concatMap (
                \x -> List.range 0 (1 + maxYForX x) |> List.map (Vec2 x)
            )

isSquare2 : Vec2 -> Array Bool -> Vec2 -> Vec2 -> Bool
isSquare2 s f p v =
    let
        tr = vec2Add p v
        vr = vec2RotR v
        bl = vec2Add p vr
        br = vec2Add bl v
    in
        arrGet2 s f p && arrGet2 s f tr && arrGet2 s f bl && arrGet2 s f br
            -- |> (\x -> if x then Debug.log (vec2string p) (vec2string v) |> (\_ -> x) else x)

vec2RotR : Vec2 -> Vec2
vec2RotR (Vec2 x y) = Vec2 -y x

vec2Add : Vec2 -> Vec2 -> Vec2
vec2Add (Vec2 ax ay) (Vec2 bx by) = Vec2 (ax + bx) (ay + by)

arrGet2 : Vec2 -> Array Bool -> Vec2 -> Bool
arrGet2 (Vec2 w _) f (Vec2 x y) = arrGet w f x y

vec2string : Vec2 -> String
vec2string (Vec2 x y) = "[" ++ String.fromInt x ++ "," ++ String.fromInt y ++ "]"