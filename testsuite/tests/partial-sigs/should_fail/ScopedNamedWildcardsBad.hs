{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}

module ScopedNamedWildcardsBad where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (not)

-- If named wildcards are properly scoped, this should lead to
-- a constraint (Bool ~ Char)
foo :: _a -> _
foo x = let _v = not x
            g :: _a -> _a
            g x = x
        in (g 'x')
