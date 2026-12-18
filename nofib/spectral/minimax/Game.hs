module Game where

import Prelude (fromInteger)
import Prelude (error)

import Data.List (foldr, map, (++))
import Data.Bool (otherwise)
import Data.Function ((.))
import Data.Eq (Eq((==)))
import Data.Ord (Ord((<), (>)))
import Data.String (String)
import Text.Show (Show(show))

import Board
import Tree

type Player = Evaluation -> Evaluation -> Evaluation
type Move = (Board,Evaluation)



alternate :: Piece -> Player -> Player -> Board -> [Move]
alternate _ _ _ b | fullBoard b = []
alternate _ _ _ b | static b == XWin = []
alternate _ _ _ b | static b == OWin = []
alternate player f g board = move:alternate opposition g f board'
        where
        move@(board',_) = best f possibles scores
        scores = map (bestMove opposition g f) possibles
        possibles = newPositions player board
        opposition = opposite player

opposite :: Piece -> Piece
opposite X = O
opposite O = X
opposite _ = error "opposite: unexpected argument"


best :: Player -> [Board] -> [Evaluation] -> Move
best f (b:bs) (s:ss) = best' b s bs ss
        where
        best' b'' s'' [] [] = (b'',s'')
        best' b1 s1 (b':bs') (s':ss') | s1==(f s1 s') = best' b1 s1 bs' ss'
                                  | otherwise       = best' b' s' bs' ss'
        best' _ _ _ _ = error "best': unexpected arguments"
best _ _ _ = error "best: unexpected arguments"

showMove :: Move -> String
showMove (b,e) = show e ++ "\n" ++ showBoard b

bestMove :: Piece -> Player -> Player -> Board -> Evaluation
bestMove p f g = (mise f g) . cropTree . mapTree static . searchTree p

cropTree :: (Tree Evaluation) -> (Tree Evaluation)
cropTree (Branch a []) = (Branch a [])
cropTree (Branch (Score x) l) = Branch (Score x) (map cropTree l)
cropTree (Branch x _) = Branch x []

searchTree :: Piece -> Board -> (Tree Board)
searchTree p board = prune 5 (repTree (newPositions p) (newPositions (opposite p)) board)

mise :: Player -> Player -> (Tree Evaluation) -> Evaluation
mise _ _ (Branch a []) = a
mise f g (Branch _ l) = foldr f (g OWin XWin) (map (mise g f) l)


max' :: Evaluation -> Evaluation -> Evaluation
max' XWin _ = XWin
max' _ XWin = XWin
max' b OWin = b
max' OWin b = b
max' a@(Score x) b@(Score y)    | x>y = a
                                | otherwise = b

min' :: Evaluation -> Evaluation -> Evaluation
min' OWin _ = OWin
min' _ OWin = OWin
min' b XWin = b
min' XWin b = b
min' a@(Score x) b@(Score y)    | x<y = a
                                | otherwise = b

