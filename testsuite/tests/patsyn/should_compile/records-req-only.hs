{-# LANGUAGE PatternSynonyms #-}
module Main where

import Prelude (Maybe(..), Show(..), Bool(..), print)
import Prelude (error)

pattern ReqNoProv :: Show a => a -> Maybe a
pattern ReqNoProv{j} = Just j

p1 = ReqNoProv True

p7 (ReqNoProv _) = ReqNoProv False
p7 _ = error "p7: unexpected argument"

-- The update after a match on the synonym: ReqNoProv does not cover
-- Nothing, so the update alone may fail, an error in this compiler
p6 = case p1 of
  r@ReqNoProv{} -> r {j = False}
  _ -> error "p6: Nothing"

main = print p6
