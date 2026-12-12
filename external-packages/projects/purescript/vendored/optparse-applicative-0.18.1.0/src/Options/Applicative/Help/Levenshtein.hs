module Options.Applicative.Help.Levenshtein (
    editDistance
  ) where

import Prelude (fromInteger, negate, maybe, error)

import Data.List (length, (!!))
import Data.Bool ((&&))
import Data.Eq (Eq((==)))
import Data.Ord (Ord(min, (<), (>)))
import Data.Int (Int)
import Prelude (Num((+), (-)))
import qualified Data.List.NonEmpty as NE

-- | Calculate the Damerau-Levenshtein edit distance
--   between two lists (strings).
--
--   This is modified from
--   https://wiki.haskell.org/Edit_distance
--   and is originally from Lloyd Allison's paper
--   "Lazy Dynamic-Programming can be Eager"
--
--   It's been changed though from Levenshtein to
--   Damerau-Levenshtein, which treats transposition
--   of adjacent characters as one change instead of
--   two.
--
--   Complexity
--     O(|a|*(1 + editDistance a b))
editDistance :: Eq a => [a] -> [a] -> Int
editDistance a b =
  let
    mainDiag =
      oneDiag a b (maybe (error "head: empty list") NE.head (NE.nonEmpty uppers)) (-1 : maybe (error "head: empty list") NE.head (NE.nonEmpty lowers))
    uppers =
      eachDiag a b (mainDiag : uppers) -- upper diagonals
    lowers =
      eachDiag b a (mainDiag : lowers) -- lower diagonals

    oneDiag a' b' diagAbove diagBelow = thisdiag
      where
        doDiag [] _ _ _ _ = []
        doDiag _ [] _ _ _ = []
        -- Check for a transposition
        -- We don't add anything to nw here, the next character
        -- will be different however and the transposition
        -- will have an edit distance of 1.
        doDiag (ach:ach':as) (bch:bch':bs) nw n w
          | ach' == bch && ach == bch'
          = nw : doDiag (ach' : as) (bch' : bs) nw (maybe (error "tail: empty list") NE.tail (NE.nonEmpty n)) (maybe (error "tail: empty list") NE.tail (NE.nonEmpty w))
        -- Standard case
        doDiag (ach:as) (bch:bs) nw n w =
          let
            me =
              if ach == bch then
                nw
              else
                1 + min3 (maybe (error "head: empty list") NE.head (NE.nonEmpty w)) nw (maybe (error "head: empty list") NE.head (NE.nonEmpty n))
          in
            me : doDiag as bs me (maybe (error "tail: empty list") NE.tail (NE.nonEmpty n)) (maybe (error "tail: empty list") NE.tail (NE.nonEmpty w))

        firstelt = 1 + maybe (error "head: empty list") NE.head (NE.nonEmpty diagBelow)
        thisdiag = firstelt : doDiag a' b' firstelt diagAbove (maybe (error "tail: empty list") NE.tail (NE.nonEmpty diagBelow))

    eachDiag _ [] _ = []
    eachDiag _ _ [] = []
    eachDiag a' (_:bs) (lastDiag:diags) =
      let
        nextDiag = maybe (error "head: empty list") NE.head (NE.nonEmpty (maybe (error "tail: empty list") NE.tail (NE.nonEmpty diags)))
      in
        oneDiag a' bs nextDiag lastDiag : eachDiag a' bs diags

    lab =
      length a - length b

    min3 x y z =
      if x < y then
        x
      else
        min y z

  in
    maybe (error "last: empty list") NE.last (NE.nonEmpty (if lab == 0 then
        mainDiag
      else if lab > 0 then
        lowers !! (lab - 1)
      else
        uppers !! (-1 - lab)))
