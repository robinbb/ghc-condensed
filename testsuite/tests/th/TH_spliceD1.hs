{-# LANGUAGE TemplateHaskell #-}

-- We should get a civilised report of conflicting variable
-- bindings in the definition spliced in by foo

module TH_spliceD1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import TH_spliceD1_Lib

$(foo)
