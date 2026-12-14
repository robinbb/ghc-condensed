module Prog(prog) where

import Data.List (concat, map, (++))
import Data.String (String)

import Board
import Game


prog :: String -> String
prog input =
        "OXO\n" ++
        concat (map showMove game)
        where
        board "doesn't happen" = testBoard ++ testBoard
        board _                = testBoard
        game = alternate X max' min' (board input)


testBoard = [[Empty,O,Empty],[Empty,X,Empty],[Empty,Empty,Empty]]

