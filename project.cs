using System;

class Program
{
    static void Main()
    {
        Console.Write("Bütçeyi girin: ");
        double butce = Convert.ToDouble(Console.ReadLine());

        Console.Write("Zorunlu harcamayı girin: ");
        double zorunluHarcama = Convert.ToDouble(Console.ReadLine());

        Console.Write("Tüm harcamayı girin: ");
        double tumHarcama = Convert.ToDouble(Console.ReadLine());

        if (butce <= 0 || zorunluHarcama < 0 || tumHarcama < 0 || zorunluHarcama > tumHarcama || tumHarcama > butce)
        {
            Console.WriteLine("Geçersiz giriş");
            return; 
        }
        else
        {
            double puan;
            
            if (tumHarcama == 0)
            {
                puan = 100;
            }
            else
            {
                double kalanPara = butce - tumHarcama;
                double D1 = (zorunluHarcama / tumHarcama) * 50;
                double D2 = (kalanPara / butce) * 50;
                puan = D1 + D2;
            }

            string degerlendirme;
            
            if (puan < 30)
            {
                degerlendirme = "Kötü";
            }
            else if (puan < 45)
            {
                degerlendirme = "Ortalamanın altı";
            }
            else if (puan < 50)
            {
                degerlendirme = "Ortalama";
            }
            else if (puan < 65)
            {
                degerlendirme = "Ortalamanın üstü";
            }
            else if (puan < 70)
            {
                degerlendirme = "İyi";
            }
            else
            {
                degerlendirme = "Çok iyi";
            }

            Console.WriteLine($"Puan: {puan}, Değerlendirme: {degerlendirme}");
        }
    }
}
