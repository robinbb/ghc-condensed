{-# LANGUAGE TemplateHaskell #-}

-- Test #2597 (second bug)

module ShouldCompile where
import Prelude  -- prelude-imports: no dump; list the names by hand
import T2597b_Lib

bug2 = $mkBug2

