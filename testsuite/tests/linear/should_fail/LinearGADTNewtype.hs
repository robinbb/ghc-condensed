{-# LANGUAGE LinearTypes, GADTs #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
newtype A where
   A :: Int -> A
