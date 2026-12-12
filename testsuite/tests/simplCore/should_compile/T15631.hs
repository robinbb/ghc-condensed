{-# Language PartialTypeSignatures #-}

module Foo where

import Data.List (length, reverse)
import Prelude (Num((+)), seq)

f xs = let ys = reverse xs
       in ys `seq`
          let w = length xs
          in w + length (reverse (case ys of { _a:as -> as; [] -> [] }))

-- Feb 24: because of #24251 we now expect ys to be
--         evaluated early, and then case-analysed later
