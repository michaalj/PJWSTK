

Console.WriteLine(GetAvg([7,8,13,21,5,22]));
Console.WriteLine(GetMaxVal([7,8,13,21,5,22]));

static double GetAvg(int[] array)
{
    int sum = 0;
    foreach (var test in array)
    {
        sum += test;
    }

    return (double)sum / array.Length;
}

static int GetMaxVal(int[] array)
{
    int max = array[0];
    foreach (var maxElement in array)
    {
        if (maxElement > max)
        {
            max = maxElement;
        }
    }

    return max;
}