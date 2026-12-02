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
part1 i = String.toList i
    |> List.filterMap getInst
    |> List.foldl march1 (0, 0)
    |> Tuple.first

march1 : Int -> (Int, Int) -> (Int, Int)
march1 i (s, c) = (s + stepSize c i, i)

stepSize : Int -> Int -> Int
stepSize c n = if n > c then n - c else instCnt + n - c

getInst : Char -> Maybe Int
getInst c = Dict.get c instMap

instMap : Dict Char Int
instMap = String.toList insts
    |> List.indexedMap (\i c -> (c, i))
    |> Dict.fromList

instCnt : Int
instCnt = String.length insts

insts : String
insts = "roygbv"

part2 : String -> Int
part2 i = String.toList i
    |> List.filterMap getInst
    |> hist
    |> orderHist
    |> List.foldl march2 (0, 0)
    |> Tuple.first

orderHist : Dict Int Int -> List (Int, Int)
orderHist d =
    List.filterMap (\a -> Dict.get a d |> Maybe.map (\b -> (a, b))) oord

march2 : (Int, Int) -> (Int, Int) -> (Int, Int)
march2 (i, ic) (s, li) = (s + stepSize li i + (ic - 1) * instCnt, i)

hist : List Int -> Dict Int Int
hist = List.foldr histAdd Dict.empty

histAdd : Int -> Dict Int Int -> Dict Int Int
histAdd c = Dict.update c madd1

madd1 : Maybe Int -> Maybe Int
madd1 m = case m of
    Maybe.Just v -> Maybe.Just (v + 1)
    Maybe.Nothing -> Maybe.Just 1

oord : List Int
oord = String.toList insts |> List.filterMap getInst |> revTail

revTail : List Int -> List Int
revTail l = case l of
    [] -> []
    (a::r) -> a :: List.reverse r
