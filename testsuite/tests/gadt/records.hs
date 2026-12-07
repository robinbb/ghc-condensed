{-# LANGUAGE GADTs #-}

-- Tests record syntax for GADTs

module Main where

import Control.Monad ((>>))
import Prelude (fromInteger)
import Prelude (error)

import Data.Bool (Bool)
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+)), undefined)

data T a where
  T1 :: { x :: a, y :: b } -> T (a,b)
  T2 :: { x :: a }   -> T (a,b)
  T3 :: { z :: Int } -> T Bool

f xv yv = T1 { x = xv, y = yv }

g :: T a -> T a
g (T1 {x=xv, y=yv}) = T2 { x = xv }
g _ = error "g: unexpected argument"

-- h :: Num a => T a any -> a
h v = x v + 1

main = do { let t1 = T1 { y = "foo", x = 4 }
                t2 = g t1
          ; print (h (f 8 undefined))
          ; print (h t2)
        }
