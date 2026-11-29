import Data.Bounded (Bounded(maxBound, minBound))
import System.IO (print)
import Data.Ix
import Data.Int

main = print (index (minBound::Int16,maxBound) maxBound)
