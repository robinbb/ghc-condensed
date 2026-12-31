{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}

module ScopedNamedWildcardsBad where

import Prelude

-- If named wildcards are properly scoped, this should lead to
-- a constraint (Bool ~ Char)
foo :: _a -> _
foo x = let _v = not x
            g :: _a -> _a
            g y = y
        in (g 'x')
