{-# LANGUAGE TemplateHaskell #-}
module T21547 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import T21547A

data T a = T a deriving (Show)

main :: IO ()
main = do
  let _x = $$(foo [|| T () ||])
  let _y = $$(foo [|| F () ||])
  return ()
