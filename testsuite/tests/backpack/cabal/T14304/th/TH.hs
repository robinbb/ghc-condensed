{-# LANGUAGE TemplateHaskell #-}
module TH where
import Prelude  -- prelude-imports: no dump; list the names by hand
-- the splice needs indef instantiated with p's P as Sig
import Indef ()
import Sig ()
$( return [] )
