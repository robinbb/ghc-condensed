
import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.QuickCheck.Batch
import qualified Data.List.NonEmpty as NE

prop_silly :: [()] -> Bool
prop_silly xs = maybe (error "head: empty list") NE.head (NE.nonEmpty xs) == maybe (error "head: empty list") NE.head (NE.nonEmpty xs)

do_test = runTests "test" defOpt [ run prop_silly ]
