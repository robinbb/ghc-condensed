{-# LANGUAGE TemplateHaskell #-}

-- Test error message when the code in a splice
-- fails in a lazy fashion (e.g. a (head [])
-- thunk is embedded in the returned structure).

module TH where

import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List.NonEmpty as NE

$( do { ds <- [d| |] 
      ; return (maybe (error "tail: empty list") NE.tail (NE.nonEmpty ds)) }
 )
