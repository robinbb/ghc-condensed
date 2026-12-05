{-# LANGUAGE TemplateHaskell #-}
module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

$(let _slurmp :: [Maybe]
      _slurmp = []

   in pure [])
