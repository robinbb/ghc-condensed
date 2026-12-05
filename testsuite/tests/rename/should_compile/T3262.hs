{-# OPTIONS -fwarn-name-shadowing #-}

-- #3262: report shadowing in g but not f
 
module T3262 where

import Prelude (fromInteger)

import Control.Monad (Monad(return, (>>=)))
import Prelude (Num((+)))

f x = let _ignored = 10 in
      let _ignored = 20 in
      x + _ignored

g x = let not_ignored = 10 in
      not_ignored + (let not_ignored = 20 in
                     x + not_ignored)

mf x = do let _ignored = 10
          let _ignored = 20
          return (x + _ignored)

mg x = do let not_ignored = 10
          y <- return not_ignored
          let not_ignored = 20
          return (x + y + not_ignored)
