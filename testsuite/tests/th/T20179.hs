{-# LANGUAGE TemplateHaskell #-}
module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

$(let slurmp :: [Maybe]
      slurmp = []

   in pure [])
