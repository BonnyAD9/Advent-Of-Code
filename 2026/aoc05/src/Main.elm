module Main exposing (main)

import Browser
import Html exposing (Html, button, div, text, textarea)
import Html.Events exposing (onClick, onInput)
import Dict exposing (Dict)
import Set exposing (Set)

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
part1 i = String.trim i
    |> String.split " "
    |> List.indexedMap (\idx s -> (idx, parseBut s))
    |> Dict.fromList
    |> pressUpToNButs 3
    |> Set.toList
    |> List.sum

type But
    = App Int
    | Mul Int
    | Div Int
    | Drep Int Int
    | Oct
    | Bksp

pressUpToNButs : Int -> Dict Int But -> Set Int
pressUpToNButs n d = List.range 1 n
    |> List.foldr (pressNButs d) (Set.fromList [0])

pressNButs : Dict Int But -> Int -> Set Int -> Set Int
pressNButs d n r = pressNButsI n (Dict.size d ^ n - 1) r d

pressNButsI : Int -> Int -> Set Int -> Dict Int But -> Set Int
pressNButsI c n r d = if n < 0
    then r
    else pressNButsI c (n - 1) (Set.insert (pressButs c 0 n d) r) d

pressButs : Int -> Int -> Int -> Dict Int But -> Int
pressButs c s b d =
    let
        ds = Dict.size d
        ns = Dict.get (modBy ds b) d |> Maybe.withDefault (Div 1) |> pressBut s
    in
        if c == 0 then s else pressButs (c - 1) ns (b // ds) d

pressBut : Int -> But -> Int
pressBut s b = case b of
    App n -> s * 10 + n
    Mul n -> s * n
    Div n -> s // n
    Drep o n -> drep o n s
    Oct -> oct s
    Bksp -> s // 10

oct : Int -> Int
oct n = if n == 0 then 0 else oct (n // 8) * 10 + modBy 8 n

drep : Int -> Int -> Int -> Int
drep o n d = if d == 0 && o == 0 then n else drepI o n d

drepI : Int -> Int -> Int -> Int
drepI o n d =
    let 
        md = modBy 10 d
        nd = if md == o then n else md
    in
        if d == 0 then 0 else drepI o n (d // 10) * 10 + nd

parseBut : String -> But
parseBut s =
    let 
        st = String.filter (\c -> c /= '[' && c /= ']') s |> String.split "->"
    in
        case st of
            ["oct"] -> Oct
            ["bksp"] -> Bksp
            [a, b] -> Drep (stoiz a) (stoiz b)
            [a] -> if String.startsWith "*" a then
                    String.dropLeft 1 a |> stoiz |> Mul
                else if String.startsWith "/" a then
                    String.dropLeft 1 a |> stoiz |> Div
                else
                    stoiz a |> App
            _ -> Div 1

stoiz : String -> Int
stoiz s = String.toInt s |> Maybe.withDefault 0

part2 : String -> Int
part2 i = String.trim i
    |> String.split " "
    |> List.map parseBut
    |> getAllOptions 0
    |> Set.toList
    |> List.sum

getAllOptions : Int -> List But -> Set Int
getAllOptions i = getAllOptionsI (Set.empty, [i])

getAllOptionsI : (Set Int, List Int) -> List But -> Set Int
getAllOptionsI (s, l) b = case l of
    [] -> s
    n::lr -> getAllOptionsI (tryEveryBut b n (s, lr)) b

tryEveryBut : List But -> Int -> (Set Int, List Int) -> (Set Int, List Int)
tryEveryBut bs n sl = case bs of
    [] -> sl
    b::r -> addValue (pressBut n b) sl |> tryEveryBut r n

addValue : Int -> (Set Int, List Int) -> (Set Int, List Int)
addValue i (s, l) = if i > 9999 || Set.member i s
    then (s, l)
    else (Set.insert i s, i::l)