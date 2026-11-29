{-# LANGUAGE TypeApplications #-}

module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo = notInScope @Bool True

