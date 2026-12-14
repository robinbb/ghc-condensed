module Problem(readProblem) where

import Prelude (fromInteger, maybe)
import Prelude (error)

import Data.List (concat, filter, foldr, lines, reverse,
                  splitAt, take, words, zipWith)
import Data.Bool (not, (||))
import Data.Function ((.))
import Data.Eq (Eq((/=), (==)))
import Data.Int (Int)
import Data.String (String)
import Text.Read (read)

import Data.Char(isUpper,toLower)
import Board
import qualified Data.List.NonEmpty as NE

readProblem :: String -> (Board, (Colour, Int))
readProblem = parseProblem . lines

comment s = (s == [] || take 2 s == "--")

parseProblem :: [String] -> (Board, (Colour, Int))
parseProblem s = (bd, gl)
        where
        bd = parseBoard bdtxt
        gl = parseGoal gltxt
        (bdtxt, gltxt) = splitAt 8 (filter (not . comment) s)

parseBoard :: [String] -> Board
parseBoard = convert . concat . zipWith parseRank (reverse [1..8])
        where
        convert = foldr addPiece emptyBoard
        addPiece (p,sq) = putPieceAt sq p

parseRank r = concat . zipWith (parseSquare r) [1..8] . filter (/= ' ')

parseSquare _ _ '-' = []
parseSquare r f  c  =
        [((clr,kin), (f,r))]
        where
        clr = if isUpper c then Black else White
        kin = case toLower c of
              'k' -> King
              'q' -> Queen
              'r' -> Rook
              'b' -> Bishop
              'n' -> Knight
              'p' -> Pawn
              _ -> error "kin: unexpected value"

parseGoal :: [String] -> (Colour, Int)
parseGoal [gltxt] = (c, n)
        where
        ws = words gltxt
        c  = read (maybe (error "head: empty list") NE.head (NE.nonEmpty ws))
        n  = read (maybe (error "last: empty list") NE.last (NE.nonEmpty ws))
parseGoal _ = error "parseGoal: unexpected argument"
