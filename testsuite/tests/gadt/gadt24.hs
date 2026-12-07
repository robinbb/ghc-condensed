{-# LANGUAGE GADTs #-}

-- Test for #1396
-- Panics in GHC 6.6.1

module ShouldCompile where
import Prelude (error)

data Right provides final where
  RightNull :: Right final final
  RightCons :: b -> Right a final -> Right (b -> a) final

collapse_right :: right -> Right right final -> final
--collapse_right f (RightNull)     = f
collapse_right f (RightCons b r) = collapse_right (f b) r
collapse_right _ _ = error "collapse_right: unexpected arguments"
