{-# LANGUAGE OrPatterns #-}
{-# LANGUAGE ViewPatterns #-}

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)

import Data.List (length)
import Data.Either (Either(Left, Right))
import Data.Bool (Bool(False, True))
import Data.Function (id)
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ordering(EQ, LT))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (print)
import Prelude (error, undefined)

main = do
  print ((f1 3) == 1)
  print ((f1 5) == 3)

  print ((f2 [0,2,4]) == 1)
  print ((f2 [1,3]) == 2)

  print ((f3 4 4) == True)
  print ((f3 3 8) == True)

  print (f4 LT True  == 1)
  print (f4 LT False == 2)
  print (f4 EQ True  == 1)
  print (f4 EQ False == 3)

  print (a3 == 3)
  print (a4 == True)
  print (a5 == True)
  print (a6 == False)

  print backtrack

f1 x = case x of
  3 -> 1
  4 -> 2
  3;4;5 -> 3
  _ -> error "f1: unexpected value"

f2 y = case y of
  (_:2:_ ; 1:_) | length y /= 2 -> 1
  ([1,2] ; 1:3:_)-> 2
  _ ; _ -> 3

f3 :: (Eq a, Show a) => a -> a -> Bool
f3 a (((== a) -> True) ; (show -> "8")) = True
f3 _ _ = False

f4 :: Ordering -> Bool -> Int
f4 (LT; EQ) True  = 1
f4 LT       False = 2
f4 _        False = 3
f4 _ _ = error "f4: unexpected arguments"
{-# NOINLINE f4 #-}

a3 = (\case (1 ; 2) -> 3
            _ -> error "a3: unexpected value") 1
a4 = (\case (Left 0 ; Right 1) -> True
            _ -> error "a4: unexpected value") (Right 1)
a5 = (\case (([1] ; [2, _]) ; ([3, _, _] ; [4, _, _, _])) -> True
            _ -> error "a5: unexpected value") [4, undefined, undefined, undefined]
a6 = (\case (1 ; 2 ; 3) -> False
            _ -> error "a6: unexpected value") 3

backtrack :: String
backtrack = case (True, error "backtracking") of
  ((True, _) ; (_, True))
    | id False -> error "inaccessible"
  _ -> error "no backtracking"
