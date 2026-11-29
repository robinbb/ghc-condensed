{-# LANGUAGE GADTs #-}

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Kind error
data RInt a where R :: RInt
