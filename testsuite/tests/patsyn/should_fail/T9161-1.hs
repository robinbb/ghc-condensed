{-# LANGUAGE PatternSynonyms #-}

module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

pattern PATTERN = ()

wrongLift :: PATTERN
wrongLift = undefined
