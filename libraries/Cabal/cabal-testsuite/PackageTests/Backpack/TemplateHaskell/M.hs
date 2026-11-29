{-# LANGUAGE TemplateHaskell #-}
module M where
import Prelude  -- prelude-imports: no dump; list the names by hand
$( [d| x = True |] )
