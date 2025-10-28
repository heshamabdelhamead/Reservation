//
//  CollectionViewFunctions.swift
//  Calendar
//
//  Created by hesham abd elhamead on 15/11/2023.
//

import Foundation
import UIKit
extension ViewController {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {

        if reservationType == .range{
            handleCellSelection(at: indexPath)
            // collectionView.reloadItems(at: [indexPath])
            collectionView.reloadItems(at: selectedIndices)
           // calendarCollectionView.reloadData()
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        deselectCellsBasedOnValues()
        selectedDates = []
        curentSelectedDates = []
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        
        let cell = (collectionView.cellForItem(at: indexPath) as? CalendarCollectionViewCell)!
        if cell.date.text == ""{
            return false
        }
        
        
        //
        // Handle cell selection
        if let unwrapDate = stringToDate(YearDates[indexPath.section][indexPath.item]){
            date = unwrapDate
        }
        
        
        // deselectDates(in: calendarCollectionView.selectedDates)
        let currentCalendar = Calendar.currentWithTimeZone
        
        
        
        
        
        
        // Check if the selected date is the end date
        //         let endDate = calendarCollectionView.selectedDates.sorted().last
        //                    if date == endDate {
        //                        return false
        //                    }
        // Check if the selected date is a weekend day
        let weekday = currentCalendar.component(.weekday, from: date)
        let isWeekend = (weekday == 5 || weekday == 6 )
        let isSat = (weekday == 7)
        let isWeekday = (weekday == 1 || weekday == 2 || weekday == 3 || weekday == 4)
        
        if isWeekend  && reservationType == .weekEnd {
            // Select all weekend days in the same week
            let weekStartDate = currentCalendar.date(from: currentCalendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date))!
            let weekEndDate = currentCalendar.date(byAdding: .day, value: 6, to: weekStartDate)!
            let nextSat = (currentCalendar.date(byAdding: .day, value: 1, to: weekEndDate))
            
            var weekendDates = generateDates(from: weekStartDate, to: weekEndDate) { (date) -> Bool in
                let weekday = currentCalendar.component(.weekday, from: date)
                
                return weekday == 5 || weekday == 6
            }
            weekendDates.append(dateToString(nextSat!) )
            selectedDates = weekendDates
            deselectedDates = selectedDates
            selectCellsBasedOnValues()
        }
        
         if isSat && reservationType == .weekEnd {
            
            let Fri = currentCalendar.date(byAdding: .day, value: -1, to: date)!
            let Thur = currentCalendar.date(byAdding: .day,value: -2, to: date)!
            var weekendDates = [dateFormatter.string(from: Thur) ,dateFormatter.string(from: Fri),dateFormatter.string(from: date)]
            selectedDates = weekendDates
            deselectedDates = selectedDates
            selectCellsBasedOnValues()
        }
    
        if isWeekday && reservationType == .weekDay   {
            let weekStartDate = currentCalendar.date(from: currentCalendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date))!
            let weekEndDate = currentCalendar.date(byAdding: .day, value: 6, to: weekStartDate)!
            let weekdayDates = generateDates(from: weekStartDate, to: weekEndDate) { (date) -> Bool in
                let weekday = currentCalendar.component(.weekday, from: date)
                return weekday >= 1 && weekday <= 4
            }
            
            selectedDates = weekdayDates
            deselectedDates = selectedDates
            selectCellsBasedOnValues()
        }
        
        if reservationType == .day {
            selectedDates = []
         //   selectedDates.append( cell.actaulDate.text!)
            selectCellsBasedOnValues()
        
           // deselectedDates = selectedDates
            return true
        }
        if reservationType == .range{
            return true
        }
        return false
        
    }
    
    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        deselectCellsBasedOnValues()
        if reservationType == .range {
            //   handleCellSelection(at: indexPath)
        }
        guard let cell = collectionView.cellForItem(at: indexPath) as? CalendarCollectionViewCell else {
            return
        }
        
        // Reset the background color for the deselected cell
        cell.backgroundColor = UIColor.white // or any other color you prefer
        
    }
    
    func collectionView(_ collectionView: UICollectionView, shouldDeselectItemAt indexPath: IndexPath) -> Bool {
        
        //deselectCellsBasedOnValues()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let cell = (collectionView.cellForItem(at: indexPath) as? CalendarCollectionViewCell)!
   
        calendarCollectionView.reloadData()
        return true
        
    }
    
    
    
    
    func generateDates(from startDate: Date, to endDate: Date, matching condition: (Date) -> Bool) -> [String] {
        
        var dateStrings: [String] = []
        var currentDate = startDate
        let currentCalendar = Calendar.currentWithTimeZone
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        while currentDate <= endDate {
            if condition(currentDate) {
                let dateString = dateFormatter.string(from: currentDate)
                dateStrings.append(dateString)
            }
            if let nextDate = currentCalendar.date(byAdding: .day, value: 1, to: currentDate) {
                currentDate = nextDate
            } else {
                break // exit the loop if unable to calculate the next date
            }
        }
        
        return dateStrings
    }
    
    func selectCellsBasedOnValues() {
        for section in 0..<calendarCollectionView.numberOfSections {
            for item in 0..<calendarCollectionView.numberOfItems(inSection: section) {
                let indexPath = IndexPath(item: item, section: section)
                if let cell = calendarCollectionView.cellForItem(at: indexPath) as? CalendarCollectionViewCell {
                    
                    let cellValue = YearDates[indexPath.section][indexPath.item]
                    if selectedDates.contains(cellValue) {
                        calendarCollectionView.selectItem(at: indexPath, animated: false, scrollPosition: [])
                       cell.backgroundColor = .blue
                        curentSelectedDates.append(indexPath)
                    }
                }
            }
        }
    }
    
    func deselectCellsBasedOnValues() {
        for section in 0..<calendarCollectionView.numberOfSections {
            for item in 0..<calendarCollectionView.numberOfItems(inSection: section) {
                let indexPath = IndexPath(item: item, section: section)
                if let cell = calendarCollectionView.cellForItem(at: indexPath) as? CalendarCollectionViewCell {
                    let cellValue = YearDates[indexPath.section][indexPath.item]
                    if deselectedDates.contains(cellValue) {
                        calendarCollectionView.deselectItem(at: indexPath, animated: false)
                        cell.backgroundColor = .white
                    }
                }
            }
        }
        
    }
    
    //MARK: - Range selection
    // Function to handle cell selection logic
    
    func handleCellSelection(at indexPath: IndexPath) {
        if selectedIndices.count >= 2 {
            // If two cells are already selected, clear the selection

          var deselectedIndices = selectedIndices
            clearSelection()
            calendarCollectionView.reloadItems(at: deselectedIndices)
            
        }

        // Add the selected cell to the array
        selectedIndices.append(indexPath)
        
        if selectedIndices.count == 2 {
            // If two cells are selected, determine the range
            let startIndexPath = selectedIndices[0]
            let endIndexPath = selectedIndices[1]
            
            // Add all the indices in the range to selectedIndices
            selectedIndices += indexPaths(from: startIndexPath, to: endIndexPath)

//            for index in selectedIndices{
//                calendarCollectionView.selectItem(at: index, animated: false,scrollPosition: [])
//                let cell = calendarCollectionView.cellForItem(at: indexPath) as? dateCell
//                cell?.backgroundColor = .blue
//            }
//            print(selectedIndices)

           calendarCollectionView.reloadItems(at: selectedIndices)
        }
       calendarCollectionView.reloadItems(at: selectedIndices)

    }

    // Function to clear the selection
    func clearSelection() {
        // Clear the selection
        selectedIndices.removeAll()
    }
    
   
    func indexPaths(from start: IndexPath, to end: IndexPath) -> [IndexPath] {
        var indices: [IndexPath] = []

        let startSection = min(start.section, end.section)
        let endSection = max(start.section, end.section)
        let startRow = (startSection == start.section) ? start.row : end.row
        let endRow = (endSection == end.section) ? end.row : start.row

       // print("startSection: \(startSection), endSection: \(endSection)")

        for section in startSection...endSection {
            let startRowInSection = (section == startSection) ? startRow : 0
            let endRowInSection = (section == endSection) ? endRow : calendarCollectionView.numberOfItems(inSection: section) - 1

        //    print("section: \(section), startRowInSection: \(startRowInSection), endRowInSection: \(endRowInSection)")

            for row in min(startRowInSection, endRowInSection)...max(startRowInSection, endRowInSection) {
                indices.append(IndexPath(row: row, section: section))
            }
        }

        return indices
    }
    
    // Function to configure cell appearance based on selection state
    func configureCell(_ cell: UICollectionViewCell, at indexPath: IndexPath) {
         
        if selectedIndices.contains(indexPath) && reservationType == .range {
            // Selected state: Set the cell background color to blue
            cell.backgroundColor = UIColor.blue
        } else {
            // Unselected state: Set the cell background color to white
            cell.backgroundColor = UIColor.white
        }
}
    
func configureCurentSelectedCell(_ cell: UICollectionViewCell, at indexPath: IndexPath) {
    if curentSelectedDates.contains(indexPath)  {
        // Selected state: Set the cell background color to blue
        cell.backgroundColor = UIColor.blue
    } else {
        // Unselected state: Set the cell background color to white
        cell.backgroundColor = UIColor.white
        

    }

}
}
extension Calendar {
    static var currentWithTimeZone: Calendar {
        var calendar = Calendar.current
        let timezone = TimeZone.current
        
        calendar.timeZone = timezone
        return calendar
    }
}

