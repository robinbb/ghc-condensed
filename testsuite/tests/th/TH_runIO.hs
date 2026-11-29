{-# LANGUAGE TemplateHaskell #-}

-- See #1678

module TH where 

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH 
 
 
-- foo = $(fail "hi")

foo = $(runIO (fail "hi"))
