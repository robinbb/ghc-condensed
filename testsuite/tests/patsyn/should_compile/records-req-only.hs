{-# LANGUAGE PatternSynonyms #-}
module Main where

import Prelude (Maybe(..), Show(..), Bool(..), print)
import Prelude (error)

pattern ReqNoProv :: Show a => a -> Maybe a
pattern ReqNoProv{j} = Just j

p1 = ReqNoProv True

p7 (ReqNoProv _) = ReqNoProv False
p7 _ = error "p7: unexpected argument"

p6 = p1 {j = False}

main = print p6
