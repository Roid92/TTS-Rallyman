function onObjectEnterContainer(container, object)
    if container == self then
        self.randomize()
        print("Damage tokens have been shuffled")
    end
end

function onObjectLeaveContainer(container, object)
    if container == self then
        self.randomize()
        print("Damage tokens have been shuffled")
    end
end