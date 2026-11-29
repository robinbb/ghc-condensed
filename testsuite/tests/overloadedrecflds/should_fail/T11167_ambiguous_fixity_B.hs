module T11167_ambiguous_fixity_B where
import Data.Int (Int)
data B = MkB { foo :: Int -> Int }
infixl 5 `foo`
